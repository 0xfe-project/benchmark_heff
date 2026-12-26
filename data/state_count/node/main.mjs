// state_count: the state is a local variable.
const N = 80_000_000;

let s = 1;
for (let i = 0; i < N; i++) s = (s * 31 + i) % 1000003;
console.log(`state ${s}`);
