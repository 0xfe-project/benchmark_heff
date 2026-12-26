// http_seq: N GETs of BASE/item/I, one after another, by node:http (an
// Agent keeping its one connection alive): the bodies' bytes added up.
// main BASE N
import http from "node:http";

function get(url, agent) {
  return new Promise((resolve, reject) => {
    http.get(url, { agent }, (res) => {
      let n = 0;
      res.on("data", (chunk) => { n += chunk.length; });
      res.on("end", () => resolve(n));
      res.on("error", reject);
    }).on("error", reject);
  });
}

const [base, ns] = process.argv.slice(2);
if (!ns) { console.log("main BASE N"); process.exit(1); }
const n = Number(ns);
const agent = new http.Agent({ keepAlive: true, maxSockets: 1 });
let bytes = 0;
for (let i = 0; i < n; i++) bytes += await get(`${base}/item/${i}`, agent);
agent.destroy();
console.log(`requests ${n} bytes ${bytes}`);
