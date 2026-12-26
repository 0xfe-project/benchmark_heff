// smallfiles: N small files made in DIR (file i: "file i\n", i % 50 + 1
// times), the directory listed (sorted), each read back, each removed, and
// DIR removed (the synchronous fs calls).  main DIR N
import { mkdirSync, writeFileSync, readdirSync, readFileSync, unlinkSync, rmdirSync } from "node:fs";
import { join } from "node:path";

const [dir, ns] = process.argv.slice(2);
if (!ns) { console.log("main DIR N"); process.exit(1); }
const n = Number(ns);
mkdirSync(dir, { recursive: true });
let written = 0;
for (let i = 0; i < n; i++) {
  try {
    writeFileSync(join(dir, `f${i}.txt`), `file ${i}\n`.repeat((i % 50) + 1));
    written++;
  } catch {}
}
const names = readdirSync(dir).sort();
let bytes = 0;
for (const name of names) {
  try { bytes += readFileSync(join(dir, name)).length; } catch {}
}
let removed = 0;
for (const name of names) {
  try { unlinkSync(join(dir, name)); removed++; } catch {}
}
rmdirSync(dir);
console.log(`files ${written} listed ${names.length} bytes ${bytes} removed ${removed}`);
