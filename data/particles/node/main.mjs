// particles: an array of objects, updated in place.  (C's integer division
// truncates toward zero: Math.trunc.)
const COUNT = 1000;
const STEPS = 400_000;

const ps = [];
for (let k = 0; k < COUNT; k++)
  ps.push({ x: (k * 7919) % 100000, y: (k * 104729) % 100000, vx: (k % 201) - 100, vy: (k % 151) - 75, hits: 0 });
for (let t = 0; t < STEPS; t++)
  for (let k = 0; k < COUNT; k++) {
    const p = ps[k];
    p.vy -= 1;
    p.x += p.vx;
    p.y += p.vy;
    if (p.x < 0) { p.x = -p.x; p.vx = -p.vx; p.hits++; }
    else if (p.x >= 100000) { p.x = 199998 - p.x; p.vx = -p.vx; p.hits++; }
    if (p.y < 0) { p.y = -p.y; p.vy = Math.trunc((-p.vy * 9) / 10); p.hits++; }
  }
let s = 0;
for (const p of ps) s += p.x + 3 * p.y + 7 * p.hits + Math.abs(p.vx) + Math.abs(p.vy);
console.log(`check ${s}`);
