// mandelbrot: the escape time of each point of a SIZE x SIZE grid over
// [-1.5, 0.5] x [-1, 1], at most MAXITER iterations of z = z^2 + c while
// |z|^2 <= 4, on Number (double); prints the sum of the iteration counts.
const SIZE = 1600;
const MAXITER = 200;

function escape(cr, ci) {
  let zr = 0.0, zi = 0.0, tr = 0.0, ti = 0.0;
  let i = 0;
  while (i < MAXITER && tr + ti <= 4.0) {
    zi = 2.0 * zr * zi + ci;
    zr = tr - ti + cr;
    tr = zr * zr;
    ti = zi * zi;
    i++;
  }
  return i;
}

let acc = 0;
for (let y = 0; y < SIZE; y++) {
  const ci = (2.0 * y) / SIZE - 1.0;
  for (let x = 0; x < SIZE; x++) acc += escape((2.0 * x) / SIZE - 1.5, ci);
}
console.log(String(acc));
