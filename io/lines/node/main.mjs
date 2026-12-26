// lines: wc and grep at once, a line at a time (a 64 KiB Buffer refilled by
// readSync, lines cut at '\n', a line across two reads joined): each line's
// words (runs of bytes other than space and tab), and whether "heff" is in
// it.  main FILE
import { openSync, readSync, closeSync } from "node:fs";

const path = process.argv[2];
if (!path) { console.log("main FILE"); process.exit(1); }
let fd;
try { fd = openSync(path, "r"); } catch { console.log(`cannot read ${path}`); process.exit(1); }

let lines = 0, words = 0, bytes = 0, matches = 0;
function line(l, newline) {
  bytes += l.length + (newline ? 1 : 0);
  if (newline) lines++;
  let inw = false;
  for (let i = 0; i < l.length; i++) {
    const c = l[i];
    if (c === 32 || c === 9) inw = false;
    else { if (!inw) words++; inw = true; }
  }
  if (l.indexOf("heff") >= 0) matches++;
}

const buf = Buffer.allocUnsafe(1 << 16);
let carry = null;
for (;;) {
  const n = readSync(fd, buf, 0, buf.length, null);
  if (n === 0) break;
  let start = 0;
  for (;;) {
    const nl = buf.indexOf(10, start);
    if (nl < 0 || nl >= n) break;
    let l = buf.subarray(start, nl);
    if (carry) { l = Buffer.concat([carry, l]); carry = null; }
    line(l, true);
    start = nl + 1;
  }
  if (start < n) {
    const rest = buf.subarray(start, n);
    carry = carry ? Buffer.concat([carry, rest]) : Buffer.from(rest);
  }
}
if (carry) line(carry, false);
closeSync(fd);
console.log(`lines ${lines} words ${words} bytes ${bytes} match ${matches}`);
