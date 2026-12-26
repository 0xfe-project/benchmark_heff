// nbody: the benchmarks game's n-body (plain scalar version), STEPS steps of
// 0.01, bodies as objects mutated in place, pairs i < j.  Prints the energy
// before and after, each as round(e * 1e9) (floor(e * 1e9 + 0.5)).
const STEPS = 10_000_000;
const PI = 3.141592653589793;
const SOLAR_MASS = 4.0 * PI * PI;
const DPY = 365.24;

class Body {
  constructor(x, y, z, vx, vy, vz, mass) {
    this.x = x; this.y = y; this.z = z;
    this.vx = vx; this.vy = vy; this.vz = vz;
    this.mass = mass;
  }
}

const planet = (x, y, z, vx, vy, vz, m) => new Body(x, y, z, vx * DPY, vy * DPY, vz * DPY, m * SOLAR_MASS);

function makeBodies() {
  const planets = [
    planet(4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694, 0.00769901118419740425, -0.0000690460016972063023, 0.000954791938424326609),
    planet(8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726862411, 0.00499852801234917238, 0.0000230417297573763929, 0.000285885980666130812),
    planet(12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618, 0.00237847173959480950, -0.0000296589568540237556, 0.0000436624404335156298),
    planet(15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322, 0.00162824170038242295, -0.0000951592254519715870, 0.0000515138902046611451),
  ];
  // the Sun moving so that the momentum is 0 (the planets' momentum only)
  let px = 0.0, py = 0.0, pz = 0.0;
  for (const b of planets) {
    px += b.vx * b.mass;
    py += b.vy * b.mass;
    pz += b.vz * b.mass;
  }
  const sun = new Body(0.0, 0.0, 0.0, 0.0 - px / SOLAR_MASS, 0.0 - py / SOLAR_MASS, 0.0 - pz / SOLAR_MASS, SOLAR_MASS);
  return [sun, ...planets];
}

function advance(bodies, dt) {
  const n = bodies.length;
  for (let i = 0; i < n; i++) {
    const b = bodies[i];
    for (let j = i + 1; j < n; j++) {
      const o = bodies[j];
      const dx = b.x - o.x, dy = b.y - o.y, dz = b.z - o.z;
      const d2 = dx * dx + dy * dy + dz * dz;
      const mag = dt / (d2 * Math.sqrt(d2));
      b.vx -= dx * o.mass * mag;
      b.vy -= dy * o.mass * mag;
      b.vz -= dz * o.mass * mag;
      o.vx += dx * b.mass * mag;
      o.vy += dy * b.mass * mag;
      o.vz += dz * b.mass * mag;
    }
  }
  for (const b of bodies) {
    b.x += dt * b.vx;
    b.y += dt * b.vy;
    b.z += dt * b.vz;
  }
}

function energy(bodies) {
  let e = 0.0;
  for (let i = 0; i < bodies.length; i++) {
    const b = bodies[i];
    e += 0.5 * b.mass * (b.vx * b.vx + b.vy * b.vy + b.vz * b.vz);
    for (let j = i + 1; j < bodies.length; j++) {
      const o = bodies[j];
      const dx = b.x - o.x, dy = b.y - o.y, dz = b.z - o.z;
      e -= (b.mass * o.mass) / Math.sqrt(dx * dx + dy * dy + dz * dz);
    }
  }
  return e;
}

const nano = (e) => Math.floor(e * 1000000000.0 + 0.5);

const bodies = makeBodies();
const e0 = nano(energy(bodies));
for (let k = 0; k < STEPS; k++) advance(bodies, 0.01);
console.log(`${e0} ${nano(energy(bodies))}`);
