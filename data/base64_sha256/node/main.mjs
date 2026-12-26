// base64_sha256: input.bin (32 MiB) encoded to Base64 (Buffer's
// toString("base64"), standard, padded) and decoded back, the round trip
// compared, and the SHA-256 (node:crypto) of the bytes and of their Base64.
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";

let s;
try { s = readFileSync("input.bin"); } catch { console.log("no input.bin"); process.exit(1); }
const e = s.toString("base64");
const d = Buffer.from(e, "base64");
const sha = (b) => createHash("sha256").update(b).digest("hex");
console.log(`encoded ${e.length}\nroundtrip ${d.equals(s) ? "ok" : "differs"}\nsha256 ${sha(s)}\nsha256 of base64 ${sha(Buffer.from(e, "latin1"))}`);
