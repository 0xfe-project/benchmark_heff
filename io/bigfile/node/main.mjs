// bigfile: read IN whole, sum its bytes and count newlines, write it to
// OUT, read OUT back and compare, remove OUT.  main IN OUT
import { readFileSync, writeFileSync, unlinkSync } from "node:fs";

const [src, dst] = process.argv.slice(2);
if (!dst) { console.log("main IN OUT"); process.exit(1); }
let s;
try { s = readFileSync(src); } catch { console.log(`cannot read ${src}`); process.exit(1); }
let sum = 0, nl = 0;
for (let i = 0; i < s.length; i++) {
  const b = s[i];
  sum += b;
  if (b === 10) nl++;
}
try { writeFileSync(dst, s); } catch { console.log(`cannot write ${dst}`); process.exit(1); }
let back = null;
try { back = readFileSync(dst); } catch {}
unlinkSync(dst);
const copy = back === null ? "unread" : back.equals(s) ? "ok" : "differs";
console.log(`bytes ${s.length} lines ${nl} sum ${sum} copy ${copy}`);
