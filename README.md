# benchmark_heff

Single-CPU benchmarks of heff against C, Rust, Go, OCaml, Koka, Swift, Java, Node, Racket, Erlang, Haskell and Python: 72 workloads, each doing the same job in every language.

- [Results](https://0xfe-project.github.io/benchmark_heff/)
- [heff over time](https://0xfe-project.github.io/benchmark_heff/history.html)

Every program does its work sequentially. Some runtimes still use other cores for garbage collection or JIT compilation, so the results show CPU time next to wall time, and on Linux every timed run is pinned to one hardware thread. Concurrency is not compared yet: heff's model, behaviour-oriented concurrency, is far from most of the other languages', and what a fair comparison would measure is still open. Such benchmarks may come later.

## Layout

| Path | Contents |
|---|---|
| `compute/`, `data/`, `io/` | The workloads. Each has a `bench.json` with its description, expected output and build and run commands, and one directory per language. A language may keep its commands in its own `impl.json`. |
| `inputs.py` | Generates the larger input files; the same bytes every time |
| `bench.py` | Builds, checks, measures and reports |
| `results/` | Raw results of the full runs, and `history.jsonl` with one line per run |
| `report/` | Page templates |
| `docs/` | The generated pages, served by GitHub Pages |

## Running

`bench.py` runs on macOS and Linux and needs only Python 3.12 or later. The workloads need zig (the C compiler), heff 0.8.4 or later (`http_server` needs a build after 0.8.4), and the toolchains of the languages you select.

```sh
python3 bench.py verify --only=fib --impl=heff-c,c       # build, run once, check the output
python3 bench.py measure --only=fib --impl=heff-c,c --out=/tmp/fib.json
python3 bench.py measure --cpu=2                         # everything, pinned to one CPU (Linux); a few hours
```

`measure` runs each program once to warm up, then three times, and reports the median. If the warm-up takes longer than `--cap` seconds (20 by default), it times one run only. `HEFF` names the compiler, `~/.heff/bin/heff` by default.

## Reading and publishing results

```sh
python3 bench.py summary RESULTS.json                    # a table in the terminal
python3 bench.py runs                                    # the recorded runs
python3 bench.py diff [A] [B]                            # two of them compared, less machine drift

python3 bench.py report MACHINE1.json MACHINE2.json
python3 bench.py add RESULTS.json                        # record a run in the history
python3 bench.py history                                 # docs/history.html
```

`report` takes one results file per machine. The history follows one machine, the Apple M4 Pro.

## License

BSD 3-Clause, the same as heff; see [LICENSE](LICENSE), which also lists the files from other projects.
