// graphemes: read input.txt (UTF-8), split it into lines and each line into
// words at ' '; split each word into its grapheme clusters by
// Intl.Segmenter (UAX #29 extended clusters), count the clusters, the
// scalars and each distinct cluster (a Map keyed by the cluster's string),
// and reverse each word by its clusters into a reversed text, which is
// hashed scalar by scalar: h = (h * 31 + code point) mod 1000000007.
import { readFileSync } from "node:fs";

const P = 1000000007;
const text = readFileSync("input.txt", "utf8");
const seg = new Intl.Segmenter(undefined, { granularity: "grapheme" });
const lines = text.split("\n");
if (lines[lines.length - 1] === "") lines.pop();
let words = 0, graphemes = 0, scalars = 0;
const counts = new Map();
const out = [];
for (const line of lines) {
  const rev = [];
  for (const word of line.split(" ")) {
    words++;
    const g = Array.from(seg.segment(word), (s) => s.segment);
    graphemes += g.length;
    for (const c of g) {
      for (const _ of c) scalars++;
      counts.set(c, (counts.get(c) ?? 0) + 1);
    }
    rev.push(g.reverse().join(""));
  }
  out.push(rev.join(" "), "\n");
}
const reversed = out.join("");
let h = 0;
for (const ch of reversed) h = (h * 31 + ch.codePointAt(0)) % P;
let max = 0;
for (const v of counts.values()) if (v > max) max = v;
console.log(`lines ${lines.length}`);
console.log(`words ${words}`);
console.log(`graphemes ${graphemes}`);
console.log(`scalars ${scalars}`);
console.log(`distinct ${counts.size}`);
console.log(`maxcount ${max}`);
console.log(`hash ${h}`);
