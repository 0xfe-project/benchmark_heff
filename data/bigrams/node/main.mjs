// bigrams: the text split into lines and each line into words at ' ', each
// word and each pair of consecutive words on a line (a key "w1 w2" built by
// concatenation) counted in a Map; the bigram keys sorted (byte order: the
// text is ASCII, so UTF-16 code unit order is the same).
import { readFileSync } from "node:fs";

const P = 1000000007;
const text = readFileSync("input.txt", "latin1");
const counts1 = new Map();
const counts2 = new Map();
let words = 0, bigrams = 0;
for (const line of text.split("\n")) {
  if (line === "") continue;
  const ws = line.split(" ");
  for (let i = 0; i < ws.length; i++) {
    const w = ws[i];
    counts1.set(w, (counts1.get(w) ?? 0) + 1);
    words++;
    if (i > 0) {
      const key = ws[i - 1] + " " + w;
      counts2.set(key, (counts2.get(key) ?? 0) + 1);
      bigrams++;
    }
  }
}
// (the most frequent key, the smallest of those tied)
const top = (m) => {
  let bk = null, bn = 0;
  for (const [k, n] of m) if (n > bn || (n === bn && k < bk)) { bk = k; bn = n; }
  return [bk, bn];
};
const keys = [...counts2.keys()].sort();
let check = 0;
for (let r = 0; r < keys.length; r++) check = (check + (r + 1) * counts2.get(keys[r])) % P;
const [tw, tn] = top(counts1);
const [tb, tbn] = top(counts2);
console.log(`words ${words}\nbigrams ${bigrams}\ndistinct_words ${counts1.size}\ndistinct_bigrams ${counts2.size}\ntop_word ${tw} ${tn}\ntop_bigram ${tb} ${tbn}\ncheck ${check}`);
