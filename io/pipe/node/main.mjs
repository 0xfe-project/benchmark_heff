// pipe: stdin to stdout, a line at a time (a 64 KiB Buffer refilled by
// readSync from fd 0, lines cut at '\n'; output gathered in a 64 KiB Buffer
// written by writeSync to fd 1): each line as "N\tLINE\n", N its number
// from 1, LINE with a-z made A-Z.
import { readSync, writeSync } from "node:fs";

const OUT = 1 << 16;
const out = Buffer.allocUnsafe(OUT);
let olen = 0;

function flush() {
  let off = 0;
  while (off < olen) {
    try {
      off += writeSync(1, out, off, olen - off);
    } catch (e) {
      if (e.code !== "EAGAIN") throw e;
    }
  }
  olen = 0;
}

function put(src, start, end) {
  while (start < end) {
    if (olen === OUT) flush();
    const n = Math.min(end - start, OUT - olen);
    src.copy(out, olen, start, start + n);
    olen += n;
    start += n;
  }
}

function putByte(b) {
  if (olen === OUT) flush();
  out[olen++] = b;
}

let no = 0;
function line(l) {
  for (let i = 0; i < l.length; i++) if (l[i] >= 97 && l[i] <= 122) l[i] -= 32;
  const num = Buffer.from(String(++no) + "\t", "latin1");
  put(num, 0, num.length);
  put(l, 0, l.length);
  putByte(10);
}

function read(buf) {
  for (;;) {
    try {
      return readSync(0, buf, 0, buf.length, null);
    } catch (e) {
      if (e.code === "EOF") return 0;
      if (e.code !== "EAGAIN") throw e;
    }
  }
}

const buf = Buffer.allocUnsafe(1 << 16);
let carry = null;
for (;;) {
  const n = read(buf);
  if (n === 0) break;
  let start = 0;
  for (;;) {
    const nl = buf.indexOf(10, start);
    if (nl < 0 || nl >= n) break;
    let l = buf.subarray(start, nl);
    if (carry) { l = Buffer.concat([carry, l]); carry = null; }
    line(l);
    start = nl + 1;
  }
  if (start < n) {
    const rest = buf.subarray(start, n);
    carry = carry ? Buffer.concat([carry, rest]) : Buffer.from(rest);
  }
}
if (carry) line(carry);
flush();
