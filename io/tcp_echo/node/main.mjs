import { connect } from "node:net";

const SIZE = 64;
const CYCLE = 95;
const [host, port, count] = process.argv.slice(2);
if (count === undefined) {
  console.log("main HOST PORT ROUNDS");
  process.exit(1);
}
const rounds = Number(count);
const pattern = Buffer.from(Array.from({ length: CYCLE + SIZE }, (_, j) => 32 + (j % CYCLE)));
const reply = Buffer.alloc(SIZE);
let round = 0;
let have = 0;
let bytes = 0;
let sum = 0;

const socket = connect({ host, port: Number(port), noDelay: true });

function send() {
  const start = round % CYCLE;
  socket.write(pattern.subarray(start, start + SIZE));
}

socket.on("connect", send);
socket.on("data", (chunk) => {
  have += chunk.copy(reply, have);
  if (have < SIZE) return;
  bytes += have;
  sum += reply[round % SIZE];
  have = 0;
  round += 1;
  if (round < rounds) send();
  else {
    socket.end();
    console.log(`rounds ${rounds} bytes ${bytes} sum ${sum}`);
  }
});
socket.on("error", (error) => {
  console.error(error);
  process.exit(1);
});
