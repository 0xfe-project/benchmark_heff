// parsing_dollars: a parser of lines of '$'s reading characters made on
// demand by a feeder object (its i, j: for i in 1..N, a '\n' then i
// '$'s, then one more '\n'); each line's count emitted to a summer
// object; read gives null for stop, which leaves the parse loop.
const N = 30000;

class Feeder {
  constructor(n) {
    this.n = n;
    this.i = 0;
    this.j = 0;
  }
  read() {
    if (this.i > this.n) return null; // stop
    if (this.j === 0) {
      this.i++;
      this.j = this.i;
      return "\n";
    }
    this.j--;
    return "$";
  }
}

class Summer {
  constructor() {
    this.sum = 0;
  }
  emit(a) {
    this.sum += a;
  }
}

function parse(feeder, summer) {
  let a = 0;
  for (;;) {
    const c = feeder.read();
    if (c === "$") a++;
    else if (c === "\n") {
      summer.emit(a);
      a = 0;
    } else return;
  }
}

const summer = new Summer();
parse(new Feeder(N), summer);
console.log(String(summer.sum));
