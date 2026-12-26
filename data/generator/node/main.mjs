// generator: each generator a generator function (function*, yield), the
// two pulled side by side by next().
const N = 80_000_000;

function* squares() {
  for (let i = 0; i < N; i++) yield (i * i) % 1000;
}

function* randoms() {
  let x = 42;
  for (let i = 0; i < N; i++) {
    x = (x * 48271) % 2147483647;
    yield x % 1000;
  }
}

const a = squares(), b = randoms();
let sum = 0, above = 0;
for (;;) {
  const x = a.next(), y = b.next();
  if (x.done || y.done) break;
  sum += x.value * y.value;
  if (x.value > y.value) above++;
}
console.log(`sum ${sum}\nabove ${above}`);
