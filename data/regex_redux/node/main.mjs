// regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
// headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
// matches counted, then the five IUB substitutions made one after another;
// prints the counts and the three lengths.  RegExp (V8's Irregexp), on a
// latin1 string (one char per byte).
import { readFileSync } from "node:fs";

const VARIANTS = [
  "agggtaaa|tttaccct", "[cgt]gggtaaa|tttaccc[acg]", "a[act]ggtaaa|tttacc[agt]t",
  "ag[act]gtaaa|tttac[agt]ct", "agg[act]taaa|ttta[agt]cct", "aggg[acg]aaa|ttt[cgt]ccct",
  "agggt[cgt]aa|tt[acg]accct", "agggta[cgt]a|t[acg]taccct", "agggtaa[cgt]|[acg]ttaccct",
];
const SUBST = [[/tHa[Nt]/g, "<4>"], [/aND|caN|Ha[DS]|WaS/g, "<3>"], [/a[NSt]|BY/g, "<2>"], [/<[^>]*>/g, "|"], [/\|[^|][^|]*\|/g, "-"]];

let text;
try { text = readFileSync("input.txt", "latin1"); } catch { console.log("no input.txt"); process.exit(1); }
const seq = text.replace(/>[^\n]*\n|\n/g, "");
const out = [];
for (const v of VARIANTS) out.push(`${v} ${(seq.match(new RegExp(v, "g")) ?? []).length}`);
let s = seq;
for (const [p, r] of SUBST) s = s.replace(p, r);
out.push("", text.length, seq.length, s.length);
console.log(out.join("\n"));
