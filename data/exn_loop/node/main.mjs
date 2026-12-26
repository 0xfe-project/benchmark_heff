// exn_loop: validate throws a Failure (an Error subclass carrying the code)
// when i % 3 == 0; the caller catches it.
const N = 200_000_000;

class Failure extends Error {
  constructor(code) {
    super("failure");
    this.code = code;
  }
}

function validate(i) {
  if (i % 3 === 0) throw new Failure(i % 7);
  return i % 1000;
}

let acc = 0;
for (let i = 0; i < N; i++) {
  let v;
  try {
    v = validate(i);
  } catch (e) {
    if (!(e instanceof Failure)) throw e;
    v = -e.code;
  }
  acc += v;
}
console.log(`sum ${acc}`);
