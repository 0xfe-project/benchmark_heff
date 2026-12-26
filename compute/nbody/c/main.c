// nbody: the benchmarks game's n-body (plain scalar version, no SIMD), STEPS
// steps of 0.01.  Prints the energy before and after, each as
// round(e * 1e9) (floor(e * 1e9 + 0.5)).  Built with -ffp-contract=off so
// that no a*b+c is fused, as the other implementations do not fuse.
#include <math.h>
#include <stdio.h>

#define STEPS 10000000
#define NB 5

typedef struct { double x, y, z, vx, vy, vz, mass; } Body;

static const double PI = 3.141592653589793;
#define SOLAR_MASS (4.0 * PI * PI)
#define DPY 365.24

static Body bodies[NB];

static Body planet(double x, double y, double z, double vx, double vy, double vz, double m) {
  Body b = {x, y, z, vx * DPY, vy * DPY, vz * DPY, m * SOLAR_MASS};
  return b;
}

static void init(void) {
  bodies[1] = planet(4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694, 0.00769901118419740425, -0.0000690460016972063023, 0.000954791938424326609);
  bodies[2] = planet(8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726862411, 0.00499852801234917238, 0.0000230417297573763929, 0.000285885980666130812);
  bodies[3] = planet(12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618, 0.00237847173959480950, -0.0000296589568540237556, 0.0000436624404335156298);
  bodies[4] = planet(15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322, 0.00162824170038242295, -0.0000951592254519715870, 0.0000515138902046611451);
  // the Sun moving so that the momentum is 0 (the planets' momentum only)
  double px = 0.0, py = 0.0, pz = 0.0;
  for (int i = 1; i < NB; i++) {
    px += bodies[i].vx * bodies[i].mass;
    py += bodies[i].vy * bodies[i].mass;
    pz += bodies[i].vz * bodies[i].mass;
  }
  Body sun = {0.0, 0.0, 0.0, 0.0 - px / SOLAR_MASS, 0.0 - py / SOLAR_MASS, 0.0 - pz / SOLAR_MASS, SOLAR_MASS};
  bodies[0] = sun;
}

static void advance(double dt) {
  for (int i = 0; i < NB; i++) {
    Body *b = &bodies[i];
    for (int j = i + 1; j < NB; j++) {
      Body *o = &bodies[j];
      double dx = b->x - o->x, dy = b->y - o->y, dz = b->z - o->z;
      double d2 = dx * dx + dy * dy + dz * dz;
      double mag = dt / (d2 * sqrt(d2));
      b->vx -= dx * o->mass * mag;
      b->vy -= dy * o->mass * mag;
      b->vz -= dz * o->mass * mag;
      o->vx += dx * b->mass * mag;
      o->vy += dy * b->mass * mag;
      o->vz += dz * b->mass * mag;
    }
  }
  for (int i = 0; i < NB; i++) {
    Body *b = &bodies[i];
    b->x += dt * b->vx;
    b->y += dt * b->vy;
    b->z += dt * b->vz;
  }
}

static double energy(void) {
  double e = 0.0;
  for (int i = 0; i < NB; i++) {
    Body *b = &bodies[i];
    e += 0.5 * b->mass * (b->vx * b->vx + b->vy * b->vy + b->vz * b->vz);
    for (int j = i + 1; j < NB; j++) {
      Body *o = &bodies[j];
      double dx = b->x - o->x, dy = b->y - o->y, dz = b->z - o->z;
      e -= b->mass * o->mass / sqrt(dx * dx + dy * dy + dz * dz);
    }
  }
  return e;
}

static long long nano(double e) { return (long long)floor(e * 1000000000.0 + 0.5); }

int main(void) {
  init();
  long long e0 = nano(energy());
  for (int k = 0; k < STEPS; k++) advance(0.01);
  printf("%lld %lld\n", e0, nano(energy()));
  return 0;
}
