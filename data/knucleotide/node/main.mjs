// knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
// the >THREE sequence (upper-cased) and its k-mers counted in a Map (each
// a substring) for k = 1, 2, 3, 4, 6, 12, 18; prints the 1-mers and 2-mers
// by count (then by name) and the counts of five sequences.  (Counts, not
// the game's percentages: no float to round.)
import { readFileSync } from "node:fs";

function count(seq, k) {
  const m = new Map();
  for (let i = 0; i + k <= seq.length; i++) {
    const w = seq.substring(i, i + k);
    m.set(w, (m.get(w) ?? 0) + 1);
  }
  return m;
}

let text;
try { text = readFileSync("input.txt", "latin1"); } catch { console.log("no input.txt"); process.exit(1); }
const start = text.indexOf("\n", text.indexOf(">THREE")) + 1;
const end = text.indexOf(">", start);
const seq = text.slice(start, end < 0 ? text.length : end).replaceAll("\n", "").toUpperCase();
const out = [];
for (const k of [1, 2]) {
  const all = [...count(seq, k)].sort((a, b) => b[1] - a[1] || (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0));
  for (const [name, c] of all) out.push(`${name} ${c}`);
  out.push("");
}
for (const s of ["GGT", "GGTA", "GGTATT", "GGTATTTTAATT", "GGTATTTTAATTTATAGT"]) out.push(`${count(seq, s.length).get(s) ?? 0}\t${s}`);
console.log(out.join("\n"));
