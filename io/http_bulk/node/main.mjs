// http_bulk: M GETs of BASE/blob/SIZE, one after another, by node:http (an
// Agent keeping its connection alive), each body read whole (its chunks
// concatenated): the bodies' bytes added up, and of each its first, middle
// and last byte.  main BASE M SIZE
import http from "node:http";

function get(url, agent) {
  return new Promise((resolve, reject) => {
    http.get(url, { agent }, (res) => {
      const chunks = [];
      res.on("data", (chunk) => chunks.push(chunk));
      res.on("end", () => resolve(Buffer.concat(chunks)));
      res.on("error", reject);
    }).on("error", reject);
  });
}

const [base, ms, size] = process.argv.slice(2);
if (!size) { console.log("main BASE M SIZE"); process.exit(1); }
const m = Number(ms);
const agent = new http.Agent({ keepAlive: true, maxSockets: 1 });
let bytes = 0, sample = 0;
for (let i = 0; i < m; i++) {
  const b = await get(`${base}/blob/${size}`, agent);
  bytes += b.length;
  if (b.length > 0) sample += b[0] + b[b.length >> 1] + b[b.length - 1];
}
agent.destroy();
console.log(`requests ${m} bytes ${bytes} sample ${sample}`);
