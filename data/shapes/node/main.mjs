// shapes: an array of shape objects (a class per kind, each with area,
// perimeter and scale methods), measured and rescaled in place.
const COUNT = 1000;
const PASSES = 100_000;
const PI = 3.141592653589793;

class Circle {
  constructor(a) { this.a = a; }
  area() { return PI * this.a * this.a; }
  perimeter() { return 2.0 * PI * this.a; }
  scale(f) { this.a *= f; }
}

class Rect {
  constructor(a, b) { this.a = a; this.b = b; }
  area() { return this.a * this.b; }
  perimeter() { return 2.0 * (this.a + this.b); }
  scale(f) { this.a *= f; this.b *= f; }
}

class Tri {
  constructor(a, b, c) { this.a = a; this.b = b; this.c = c; }
  area() {
    const h = (this.a + this.b + this.c) * 0.5;
    return Math.sqrt(h * (h - this.a) * (h - this.b) * (h - this.c));
  }
  perimeter() { return this.a + this.b + this.c; }
  scale(f) { this.a *= f; this.b *= f; this.c *= f; }
}

function shape(k) {
  if (k % 3 === 0) return new Circle(1.0 + (k % 17) * 0.25);
  if (k % 3 === 1) return new Rect(1.0 + (k % 13) * 0.5, 2.0 + (k % 7) * 0.25);
  const t = (k % 5) * 0.5;
  return new Tri(3.0 + t, 4.0 + t, 5.0 + t);
}

const ss = Array.from({ length: COUNT }, (_, k) => shape(k));
let acc = 0.0;
for (let p = 0; p < PASSES; p++) {
  for (const s of ss) {
    acc = acc + s.area();
    acc = acc + s.perimeter();
  }
  const f = p % 2 === 0 ? 1.25 : 0.8;
  for (const s of ss) s.scale(f);
}
console.log(`check ${Math.floor(acc)}`);
