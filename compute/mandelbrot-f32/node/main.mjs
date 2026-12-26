// mandelbrot-f32: mandelbrot's escape times in single precision over a
// SIZE x SIZE grid of [-1.5, 0.5] x [-1, 1], at most MAXITER iterations;
// prints the sum of the iteration counts.  Every operation rounded to
// float32 by Math.fround (exact for + - * / done on doubles).
const SIZE = 1600;
const MAXITER = 200;
const f = Math.fround;

function escape(cr, ci) {
  let zr = 0, zi = 0, tr = 0, ti = 0;
  let i = 0;
  while (i < MAXITER && f(tr + ti) <= 4.0) {
    zi = f(f(2.0 * zr * zi) + ci);
    zr = f(f(tr - ti) + cr);
    tr = f(zr * zr);
    ti = f(zi * zi);
    i++;
  }
  return i;
}

const coord = (k, off) => f(f((2.0 * k) / SIZE) - off);

let acc = 0;
for (let y = 0; y < SIZE; y++) {
  const ci = coord(y, 1.0);
  for (let x = 0; x < SIZE; x++) acc += escape(coord(x, 1.5), ci);
}
console.log(String(acc));
