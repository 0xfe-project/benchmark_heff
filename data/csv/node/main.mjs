// csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
// may be quoted, "" a quote inside) parsed by a hand-written RFC 4180
// state machine over the text (node has no CSV module), and per city: rows,
// the sum of the amounts (in cents), the sum of the quantities and the
// largest amount; the cities in byte order.
import { readFileSync } from "node:fs";

let s;
try { s = readFileSync("input.csv", "latin1"); } catch { console.log("no input.csv"); process.exit(1); }
const n = s.length;
let i = s.indexOf("\n") + 1;
const cities = new Map();
let rows = 0;
const field = [];
while (i < n) {
  field.length = 0;
  for (;;) {
    if (s.charCodeAt(i) === 34) {
      let v = "";
      i++;
      for (;;) {
        const q = s.indexOf('"', i);
        v += s.slice(i, q);
        if (s.charCodeAt(q + 1) === 34) { v += '"'; i = q + 2; continue; }
        i = q + 1;
        break;
      }
      field.push(v);
    } else {
      let e = i;
      while (e < n) { const c = s.charCodeAt(e); if (c === 44 || c === 10) break; e++; }
      field.push(s.slice(i, e));
      i = e;
    }
    if (i >= n || s.charCodeAt(i) === 10) { i++; break; }
    i++;
  }
  rows++;
  const cents = Number(field[3].replace(".", ""));
  const qty = Number(field[4]);
  let c = cities.get(field[2]);
  if (!c) cities.set(field[2], (c = { rows: 0, cents: 0, qty: 0, max: 0 }));
  c.rows++;
  c.cents += cents;
  c.qty += qty;
  if (cents > c.max) c.max = cents;
}
const out = [`rows ${rows}`];
for (const k of [...cities.keys()].sort()) {
  const c = cities.get(k);
  out.push(`${k} ${c.rows} ${c.cents} ${c.qty} ${c.max}`);
}
console.log(out.join("\n"));
