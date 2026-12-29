#!/usr/bin/env python3
import argparse
import datetime
import hashlib
import json
import math
import os
import platform
import re
import signal
import statistics
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
GROUPS = ("compute", "data", "io")
RESULTS = ROOT / "results"
HISTORY = RESULTS / "history.jsonl"
PAGES = ROOT / "docs"
TEMPLATES = ROOT / "report"
IMPLS = ["heff-c", "c", "rust", "go", "ocaml", "koka", "swift", "java", "node", "racket", "erlang", "haskell", "python"]
MEASURED = [*IMPLS[:1], "heff-c-stream", *IMPLS[1:]]
CONTROL = ["c", "rust", "go"]
MIN_NOISE = 0.03
VERSIONS = {
    "zig": "zig version",
    "rustc": "rustc --version | cut -d' ' -f2-",
    "Go": "go env GOVERSION | tr -d go",
    "OCaml": "ocamlopt -version",
    "Koka": "koka --version | sed -n '1s/Koka \\([^,]*\\).*/\\1/p'",
    "Swift": "swiftc --version 2>/dev/null | sed -n 's/.*Swift version \\([0-9.]*\\).*/\\1/p'",
    "Java": "java --version | sed -n '1s/^[^0-9]*\\([0-9.]*\\).*/\\1/p'",
    "Node": "node --version | tr -d v",
    "Racket": "racket --version | sed 's/.* v\\([0-9.]*\\).*/\\1/'",
    "Erlang/OTP": "erl -noshell -eval 'io:put_chars(erlang:system_info(otp_release)), halt().'",
    "GHC": "ghc --numeric-version",
    "Python": "python3 --version | cut -d' ' -f2",
}


def benches(only=None):
    for group in GROUPS:
        for file in sorted((ROOT / group).glob("*/bench.json")):
            bench = json.loads(file.read_text())
            bench.setdefault("name", file.parent.name)
            impls = bench.setdefault("impls", {})
            for fragment in sorted(file.parent.glob("*/impl.json")):
                impls.update(json.loads(fragment.read_text()))
            for spec in impls.values():
                if reason := spec.get("skip_on", {}).get(sys.platform):
                    spec["skip"] = reason
            if not only or bench["name"] in only:
                yield group, file.parent, bench


def passed(result):
    return result["status"].startswith("PASS")


def impl_name(result):
    return re.sub(r"\[.*\]$", "", result["impl"])


def geomean(values):
    return math.exp(sum(map(math.log, values)) / len(values)) if values else None


def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z")


def git(directory, *args):
    done = subprocess.run(["git", "-C", str(directory), *args], capture_output=True, text=True)
    return done.stdout.strip() if done.returncode == 0 else None


class Run:
    def __init__(self, command, cwd, timeout, cpu=None):
        def isolate():
            os.setsid()
            if cpu is not None:
                os.sched_setaffinity(0, {cpu})

        with tempfile.TemporaryFile() as out, tempfile.TemporaryFile() as err:
            start = time.perf_counter()
            child = subprocess.Popen(["/bin/sh", "-c", command], cwd=cwd, stdin=subprocess.DEVNULL, stdout=out, stderr=err, preexec_fn=isolate)
            expired = threading.Event()

            def kill():
                expired.set()
                os.killpg(child.pid, signal.SIGKILL)

            timer = threading.Timer(timeout, kill)
            timer.start()
            _, status, usage = os.wait4(child.pid, 0)
            self.wall = time.perf_counter() - start
            timer.cancel()
            child.returncode = os.waitstatus_to_exitcode(status)
            out.seek(0)
            err.seek(0)
            self.stdout = out.read().decode(errors="replace").rstrip()
            self.stderr = err.read().decode(errors="replace").rstrip()
        self.cpu = usage.ru_utime + usage.ru_stime
        self.rss = usage.ru_maxrss * (1 if sys.platform == "darwin" else 1024)
        self.failure = "timed out" if expired.is_set() else f"exit {child.returncode}" if child.returncode else None

    def problem(self, expected):
        return self.failure or (None if self.stdout == expected.rstrip() else "output differs")


def tail(text, lines=6):
    return "\n".join("        " + line for line in text.splitlines()[-lines:])


class Setup:
    def __init__(self, bench, directory, timeout):
        self.bench, self.directory, self.timeout = bench, directory, timeout

    def __enter__(self):
        command = self.bench.get("setup")
        return Run(command, self.directory, self.timeout).failure if command else None

    def __exit__(self, *_):
        if command := self.bench.get("teardown"):
            Run(command, self.directory, self.timeout)


def build(spec, directory, timeout):
    if "build" not in spec:
        return None
    done = Run(spec["build"], directory, timeout)
    return (done.stderr + "\n" + done.stdout).strip() or done.failure if done.failure else None


def verify(options):
    counts = {"PASS": 0, "FAIL": 0, "SKIP": 0}

    def say(status, impl, detail=""):
        counts[status] += 1
        print(f"  {status}  {impl:<16} {detail}", flush=True)

    for group, directory, bench in benches(options.only):
        print(f"== {bench['name']}")
        with Setup(bench, directory, options.timeout) as broken:
            for impl, spec in bench["impls"].items():
                if options.impl and impl not in options.impl:
                    continue
                if "skip" in spec:
                    say("SKIP", impl, spec["skip"])
                elif broken:
                    say("FAIL", impl, f"setup: {broken}")
                elif problem := options.build and build(spec, directory, options.timeout):
                    say("FAIL", impl, "build failed\n" + tail(problem))
                else:
                    run = Run(spec["run"], directory, options.timeout)
                    problem = run.problem(spec.get("expect", bench.get("expect", "")))
                    say("FAIL" if problem else "PASS", impl, f"{problem}\n{tail(run.stderr or run.stdout)}" if problem else f"{run.wall:.2f}s")
    print(f"\n{counts['PASS']} passed, {counts['FAIL']} failed, {counts['SKIP']} skipped")
    return 1 if counts["FAIL"] else 0


def machine(cpu):
    memory = os.sysconf("SC_PAGE_SIZE") * os.sysconf("SC_PHYS_PAGES")
    if sys.platform == "darwin":
        def sysctl(key):
            return subprocess.run(["sysctl", "-n", key], capture_output=True, text=True).stdout.strip()
        name, system = sysctl("machdep.cpu.brand_string"), "macOS " + platform.mac_ver()[0]
    else:
        name = re.search(r"model name\s*:\s*(.*)", Path("/proc/cpuinfo").read_text()).group(1)
        system = platform.freedesktop_os_release()["PRETTY_NAME"]
    return {"cpu": name, "ncpu": os.cpu_count(), "mem": memory, "system": system, "pinned": cpu is not None}


def toolchains():
    found = {name: subprocess.run(command, shell=True, capture_output=True, text=True).stdout.strip() for name, command in VERSIONS.items()}
    return ", ".join(f"{name} {version}" for name, version in found.items() if version)


def heff_identity(path, revision):
    real = Path(path).resolve()
    if not real.exists():
        return {"missing": True, "commit": revision}
    version = subprocess.run([str(real), "version"], capture_output=True, text=True)
    stat = real.stat()
    return {
        "sha256": hashlib.sha256(real.read_bytes()).hexdigest()[:16],
        "version": version.stdout.strip().removeprefix("heff ") if version.returncode == 0 else None,
        "commit": revision or git(real.parent, "rev-parse", "HEAD"),
        "built": datetime.datetime.fromtimestamp(stat.st_mtime, datetime.timezone.utc).isoformat() if stat.st_mtime > 86400 else None,
    }


def program_hash(directory):
    listed = (git(directory, "ls-files", "-co", "--exclude-standard", "--", ".") or "").splitlines()
    digest = hashlib.sha256()
    for name in sorted(set(listed)):
        if (name == "bench.json" or re.match(r"heff[^/]*/", name)) and (directory / name).exists():
            content = (directory / name).read_bytes()
            blob = hashlib.sha1(b"blob %d\0" % len(content) + content).hexdigest()
            digest.update(f"{name}\0{blob}\0".encode())
    return digest.hexdigest()[:12]


def allocations(directory, heff, timeout):
    if not (directory / "heff" / "benchmarks.hf").exists():
        return None
    found = {}
    done = Run(f"'{heff}' bench --json --time 1x heff/benchmarks.hf", directory, timeout)
    for line in done.stdout.splitlines():
        if line.startswith("{"):
            row = json.loads(line)
            found[row["name"]] = {"why": row["why"]} if row.get("why") else {key: row.get(key) for key in ("bytes_per_op", "allocs_per_op", "ns_per_op")}
    return found or {"why": f"heff bench gave nothing ({done.failure})"}


def load():
    return " ".join(f"{value:.2f}" for value in os.getloadavg())


def measure_impl(spec, bench, directory, options):
    expected = spec.get("expect", bench.get("expect", ""))
    warmup = Run(spec["run"], directory, options.timeout, options.cpu)
    if problem := warmup.problem(expected):
        return {"status": "FAIL", "why": f"warm-up: {problem}", "warmup_wall": round(warmup.wall, 3)}, warmup.stderr
    capped = warmup.wall > options.cap
    runs = []
    for _ in range(1 if capped else 3):
        run = Run(spec["run"], directory, options.timeout, options.cpu)
        if problem := run.problem(expected):
            return {"status": "FAIL", "why": problem}, run.stderr
        runs.append(run)
    walls, cpus, rsss = [round(r.wall, 3) for r in runs], [round(r.cpu, 3) for r in runs], [r.rss for r in runs]
    return {
        "wall_median": statistics.median(walls),
        "cpu_median": statistics.median(cpus),
        "rss_median": statistics.median(rsss),
        "walls": walls,
        "cpus": cpus,
        "rsss": rsss,
        "warmup_wall": round(warmup.wall, 3),
        "status": "PASS (capped: 1 warm-up + 1 run)" if capped else "PASS",
    }, ""


def measure(options):
    heff = os.environ.setdefault("HEFF", str(Path.home() / ".heff/bin/heff"))
    os.environ["PATH"] = f"{Path(heff).parent}:{os.environ['PATH']}"
    meta = {
        "started": now(),
        "load_start": load(),
        "heff_id": heff_identity(heff, options.heff_rev),
        "workloads": {"commit": git(ROOT, "rev-parse", "HEAD"), "dirty": bool(git(ROOT, "status", "--porcelain", "--", *GROUPS))},
        "machine": machine(options.cpu),
        "label": options.label or options.out.stem.removeprefix("warm-"),
        "full": not options.only and (not options.impl or {"heff-c", *CONTROL} <= options.impl),
        "toolchains": toolchains(),
        "programs": {},
        "cap_secs": options.cap,
        "timeout_secs": options.timeout,
    }
    results = []

    def save():
        options.out.write_text(json.dumps({"meta": meta, "results": results}, indent=2, ensure_ascii=False) + "\n")

    for group, directory, bench in benches(options.only):
        name = bench["name"]
        print(f"== {name}", flush=True)
        meta["programs"][name] = program_hash(directory)
        with Setup(bench, directory, options.timeout) as broken:
            for impl in MEASURED:
                spec = bench["impls"].get(impl)
                if not spec or (options.impl and impl not in options.impl):
                    continue
                detail = ""
                if "skip" in spec:
                    row = {"status": "SKIP", "why": spec["skip"]}
                elif broken:
                    row = {"status": "FAIL", "why": "setup failed"}
                elif problem := options.build and build(spec, directory, options.timeout):
                    row, detail = {"status": "FAIL", "why": "build failed"}, problem
                else:
                    row, detail = measure_impl(spec, bench, directory, options)
                    if impl == "heff-c" and passed(row) and options.allocs:
                        row["allocs"] = allocations(directory, heff, options.timeout)
                results.append({"bench": name, "impl": impl, **row})
                figures = f"wall {row['wall_median']:.3f}s  cpu {row['cpu_median']:.3f}s  rss {row['rss_median'] / 2**20:.1f} MiB" if passed(row) else row["why"]
                print(f"  {row['status'][:4]}  {impl:<14} {figures}" + (f"\n{tail(detail)}" if detail else ""), flush=True)
        save()
    meta["finished"], meta["load_end"] = now(), load()
    save()
    print(f"done: load {meta['load_start']} -> {meta['load_end']}; {options.out}")
    return 0


def fill(template, out, **values):
    text = (TEMPLATES / template).read_text()
    data = json.dumps(values, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
    out.write_text(text.replace("/*DATA*/null", data))
    print(f"wrote {out}")


def table(file):
    data = json.loads(Path(file).read_text())
    rows = {}
    for result in data["results"]:
        impl = impl_name(result)
        if impl in IMPLS:
            rows.setdefault(result["bench"], {})[impl] = (
                {
                    "wall": result["wall_median"],
                    "cpu": result["cpu_median"],
                    "rss": result["rss_median"],
                    "walls": result["walls"],
                    "capped": "capped" in result["status"],
                }
                if passed(result) else {"status": result["status"], "why": result.get("why")}
            )
    return data["meta"], rows


def platform_data(files):
    rows, sources, metas = {}, {}, {}
    for file in files.split(","):
        meta, measured = table(file)
        metas[file] = meta
        for bench, row in measured.items():
            rows.setdefault(bench, {}).update(row)
            sources.update(dict.fromkeys(row, file))
    host = meta["machine"]
    return {
        "name": re.sub(r"\(R\)|\(TM\)|^\d+th Gen |CPU.*", "", host["cpu"]).strip(),
        "system": host.get("system") or f"macOS {host['os']}",
        "ncpu": host["ncpu"],
        "memory": round(host["mem"] / 2**30),
        "pinned": host.get("pinned", False),
        "runs": [
            {
                "date": meta["started"][:10],
                "impls": [impl for impl in IMPLS if sources.get(impl) == file],
                "heff": heff_name(meta["heff_id"]) if sources.get("heff-c") == file else None,
                "toolchains": meta.get("toolchains"),
                "note": meta.get("note"),
            }
            for file, meta in metas.items()
            if file in sources.values()
        ],
        "rows": rows,
    }


def report(options):
    described = [
        {
            "name": bench["name"],
            "group": group,
            "category": bench.get("category", group),
            "desc": bench.get("description") or bench.get("note", ""),
            "skips": {impl: spec["skip"] for impl, spec in bench["impls"].items() if "skip" in spec},
        }
        for group, _, bench in benches()
    ]
    fill("page.html", options.out, impls=IMPLS, benches=described, platforms=[platform_data(files) for files in options.results])
    return 0


def history_entry(file):
    data = json.loads(Path(file).read_text())
    meta, rows, allocs = data["meta"], {}, {}
    for result in data["results"]:
        impl = impl_name(result)
        if passed(result):
            entry = {"wall": result["wall_median"], "cpu": result["cpu_median"], "rss": result.get("rss_median")}
            if impl.startswith("heff") or impl in CONTROL:
                entry["walls"] = result["walls"]
            if "capped" in result["status"]:
                entry["capped"] = True
        else:
            entry = {"status": result["status"], "why": result.get("why")}
        rows.setdefault(result["bench"], {})[impl] = entry
        if result.get("allocs") and "why" not in result["allocs"]:
            allocs[result["bench"]] = result["allocs"]
    return {
        "file": os.path.relpath(Path(file).resolve(), ROOT),
        **{key: meta.get(key) for key in ("label", "full", "started", "finished")},
        "heff": meta.get("heff_id"),
        "workloads": meta.get("workloads"),
        "machine": meta.get("machine"),
        "load": [meta.get("load_start"), meta.get("load_end")],
        "programs": meta.get("programs", {}),
        "programs_before": meta.get("programs_before", {}),
        "rows": rows,
        "allocs": allocs,
    }


def read_history():
    return [json.loads(line) for line in HISTORY.read_text().splitlines() if line.strip()]


def is_full(run):
    full = run.get("full")
    return full if full is not None else sum("wall" in row.get("heff-c", {}) for row in run["rows"].values()) >= 30


def add(options):
    entry = history_entry(options.results)
    runs = [run for run in read_history() if (run["started"], run["file"]) != (entry["started"], entry["file"])]
    HISTORY.write_text("".join(json.dumps(run, ensure_ascii=False, separators=(",", ":")) + "\n" for run in [*runs, entry]))
    print(f"history: {len(runs) + 1} runs")
    return 0


def history(options):
    kept = {"heff-c", "heff-c-stream", *CONTROL}
    runs = [
        {
            "n": number,
            **{key: run.get(key) for key in ("label", "file", "started", "finished", "heff", "workloads", "machine", "load", "programs", "programs_before")},
            "full": is_full(run),
            "rows": {bench: {impl: entry for impl, entry in row.items() if impl in kept} for bench, row in run["rows"].items()},
        }
        for number, run in enumerate(read_history(), 1)
    ]
    categories = {bench["name"]: bench.get("category", group) for group, _, bench in benches()}
    fill("history-page.html", options.out, generated=now(), control=CONTROL, categories=categories, runs=runs)
    return 0


def heff_name(heff):
    heff = heff or {}
    return heff.get("version") or (heff.get("commit") or "")[:8] or "bin:" + (heff.get("sha256") or "?")[:8]


def runs(options):
    for number, run in enumerate(read_history(), 1):
        print(f"{number:>3}  {(run['started'] or '?')[:16].replace('T', ' ')}  {run['label']:<28} {heff_name(run['heff']):<14} {len(run['rows']):>3} benches{'  full' if is_full(run) else ''}")
    return 0


def spread(entry):
    walls = entry.get("walls") or []
    return (max(walls) - min(walls)) / statistics.median(walls) if len(walls) > 1 else 0


def diff(options):
    recorded = read_history()
    measured = [run for run in recorded if any("wall" in row.get(options.impl, {}) for row in run["rows"].values())]
    before = recorded[options.a - 1] if options.a else measured[-2]
    after = recorded[options.b - 1] if options.b else measured[-1]
    print(f"{options.impl}: {after['label']} (heff {heff_name(after['heff'])}) against {before['label']} (heff {heff_name(before['heff'])})")
    if (before.get("machine") or {}).get("cpu") != (after.get("machine") or {}).get("cpu"):
        print("warning: the runs are from different machines")
    print(f"\n{'bench':<20}{'before':>9}{'after':>9}{'ratio':>8}{'less drift':>12}{'noise':>8}")
    kept = []
    for bench in sorted(set(before["rows"]) & set(after["rows"])):
        old, new = before["rows"][bench], after["rows"][bench]
        a, b = old.get(options.impl, {}), new.get(options.impl, {})
        if not a.get("wall") or not b.get("wall"):
            continue
        pairs = [(old[c], new[c]) for c in CONTROL if old.get(c, {}).get("wall") and new.get(c, {}).get("wall")]
        drift = geomean([y["wall"] / x["wall"] for x, y in pairs]) or 1
        noise = max(MIN_NOISE, spread(a), spread(b)) + (statistics.mean(max(spread(x), spread(y)) for x, y in pairs) if pairs else 0)
        ratio = b["wall"] / a["wall"]
        change = ratio / drift
        same = before["programs"].get(bench) in (after["programs"].get(bench), after.get("programs_before", {}).get(bench))
        if same:
            kept.append(change)
        verdict = "faster" if change < 1 / (1 + noise) else "slower" if change > 1 + noise else ""
        print(f"{bench:<20}{a['wall']:>9.3f}{b['wall']:>9.3f}{ratio:>8.2f}{change:>12.2f}{noise:>8.0%}  {verdict}{'' if same else ' (program changed)'}")
    if kept:
        print(f"\ngeometric mean less drift, unchanged programs: {geomean(kept):.3f} over {len(kept)}")
    return 0


def summary(options):
    _, rows = table(options.results)
    print("| benchmark | " + " | ".join(IMPLS) + " |\n|---|" + "---:|" * len(IMPLS))
    ratios = {}
    for bench, row in rows.items():
        base = row.get("c", {}).get("wall")
        cells = []
        for impl in IMPLS:
            wall = row.get(impl, {}).get("wall")
            if wall and base:
                ratios.setdefault(impl, []).append(wall / base)
            cells.append("" if not wall else f"{wall:.3f}" if impl == "c" or not base else f"{wall / base:.2f}×")
        print(f"| {bench} | " + " | ".join(cells) + " |")
    print("| **geometric mean** | " + " | ".join(f"{geomean(ratios.get(impl, [])) or 0:.2f}×" for impl in IMPLS) + " |")
    return 0


def names(text):
    return set(text.split(","))


def main():
    parser = argparse.ArgumentParser(description="Build, check, measure and report the workloads.")
    commands = parser.add_subparsers(required=True, metavar="COMMAND")

    def command(function, text):
        sub = commands.add_parser(function.__name__, help=text, description=text)
        sub.set_defaults(function=function)
        return sub

    checking = command(verify, "build and run each program once and check its output")
    measuring = command(measure, "measure wall time, CPU time and peak memory")
    for sub in (checking, measuring):
        sub.add_argument("--only", type=names, metavar="BENCH,...")
        sub.add_argument("--impl", type=names, metavar="IMPL,...")
        sub.add_argument("--timeout", type=float, default=600, metavar="SEC")
        sub.add_argument("--no-build", dest="build", action="store_false")
    measuring.add_argument("--out", type=Path, default=RESULTS / f"warm-{datetime.date.today()}.json")
    measuring.add_argument("--cpu", type=int, metavar="N", help="pin every timed run to this CPU (Linux)")
    measuring.add_argument("--cap", type=float, default=20, metavar="SEC", help="time one run only when the warm-up takes longer")
    measuring.add_argument("--no-allocs", dest="allocs", action="store_false")
    measuring.add_argument("--label")
    measuring.add_argument("--heff-rev", metavar="REV")
    reporting = command(report, "write the results page")
    reporting.add_argument("results", nargs="+", metavar="FILE,...", help="one argument per machine; a later file's languages replace an earlier one's")
    reporting.add_argument("--out", type=Path, default=PAGES / "index.html")
    command(summary, "print a results file as a table").add_argument("results", type=Path)
    command(add, "record a results file in the history").add_argument("results", type=Path)
    command(history, "write the history page").add_argument("--out", type=Path, default=PAGES / "history.html")
    command(runs, "list the recorded runs")
    comparing = command(diff, "compare two recorded runs, by number (default: the last two)")
    comparing.add_argument("a", type=int, nargs="?")
    comparing.add_argument("b", type=int, nargs="?")
    comparing.add_argument("--impl", default="heff-c")
    options = parser.parse_args()
    return options.function(options)


if __name__ == "__main__":
    sys.exit(main())
