import { createServer } from "node:http";

const GREETING = "Hello, World!";
const port = process.argv[2];
if (port === undefined) {
  console.log("main PORT");
  process.exit(1);
}
let plaintext = 0;
let json = 0;
let bytes = 0;

function answer(response, status, type, body) {
  const length = Buffer.byteLength(body);
  response.writeHead(status, { "Content-Type": type, "Content-Length": length });
  response.end(body);
  return length;
}

createServer((request, response) => {
  const { url } = request;
  if (url === "/plaintext") {
    plaintext += 1;
    bytes += answer(response, 200, "text/plain", GREETING);
  } else if (url.startsWith("/json/")) {
    json += 1;
    bytes += answer(response, 200, "application/json", JSON.stringify({ id: Number(url.slice(6)), message: GREETING }));
  } else if (url === "/quit") {
    process.stdout.write(`plaintext ${plaintext} json ${json} bytes ${bytes}\n`, () => process.exit(0));
  } else {
    answer(response, 404, "text/plain", "not found");
  }
}).listen(Number(port), "127.0.0.1");
