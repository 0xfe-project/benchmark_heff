// str_words: words split at ' ' and '\n' by a scan of the Buffer, counted
// in a Map keyed by each word's bytes as a latin1 string (one char per byte,
// so the default sort is the byte order), then sorted.
import { readFileSync } from "node:fs";

let s;
try {
  s = readFileSync("input.txt");
} catch {
  console.log("no input.txt");
  process.exit(1);
}
const counts = new Map();
let words = 0, start = 0;
const len = s.length;
for (let i = 0; i <= len; i++) {
  if (i === len || s[i] === 32 || s[i] === 10) {
    if (start < i) {
      const w = s.toString("latin1", start, i);
      counts.set(w, (counts.get(w) ?? 0) + 1);
      words++;
    }
    start = i + 1;
  }
}
const keys = [...counts.keys()].sort();
let best = 0, sum = 0;
keys.forEach((w, j) => {
  const c = counts.get(w);
  if (c > best) best = c;
  sum = (sum + (j + 1) * c) % 1000000007;
});
console.log(`words ${words}\ndistinct ${keys.length}\nmax ${best}\ncheck ${sum}`);
