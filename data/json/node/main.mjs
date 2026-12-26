// json: input.json parsed by JSON.parse, the tree walked (how many
// objects, arrays, numbers and their sum, strings and their bytes,
// booleans and nulls), then written back minified by JSON.stringify, whose
// length (in UTF-8 bytes) is printed.
import { readFileSync } from "node:fs";

let text;
try { text = readFileSync("input.json", "utf8"); } catch { console.log("no input.json"); process.exit(1); }
const root = JSON.parse(text);
const t = { objects: 0, arrays: 0, numbers: 0, sum: 0, strings: 0, bytes: 0, bools: 0, nulls: 0 };
function walk(v) {
  if (v === null) t.nulls++;
  else if (Array.isArray(v)) { t.arrays++; for (const x of v) walk(x); }
  else if (typeof v === "object") { t.objects++; for (const k in v) walk(v[k]); }
  else if (typeof v === "string") { t.strings++; t.bytes += Buffer.byteLength(v); }
  else if (typeof v === "boolean") t.bools++;
  else { t.numbers++; t.sum += Math.trunc(v); }
}
walk(root);
const out = JSON.stringify(root);
console.log(Object.entries(t).map(([k, v]) => `${k} ${v}`).join(" "));
console.log(`length ${Buffer.byteLength(out)}`);
