// str_runes: the input decoded once (Buffer toString utf8), then its code
// points iterated (codePointAt, a surrogate pair counted once), PASSES
// times.
import { readFileSync } from "node:fs";

const PASSES = 8;

let s;
try {
  s = readFileSync("input.txt").toString("utf8");
} catch {
  console.log("no input.txt");
  process.exit(1);
}
let n = 0, k = 0, sum = 0;
for (let p = 0; p < PASSES; p++) {
  for (let i = 0; i < s.length; ) {
    const c = s.codePointAt(i);
    i += c > 0xffff ? 2 : 1;
    n++;
    if (c >= 128) { k++; sum += c; }
  }
}
console.log(`runes ${n}\nnonascii ${k}\ncpsum ${sum}`);
