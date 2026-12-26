# nbody: the benchmarks game's n-body (plain scalar version), STEPS steps of
# 0.01, bodies as objects mutated in place, pairs i < j.  Prints the energy
# before and after, each as round(e * 1e9) (floor(e * 1e9 + 0.5)).
import math

STEPS = 10_000_000
PI = 3.141592653589793
SOLAR_MASS = 4.0 * PI * PI
DPY = 365.24


class Body:
    __slots__ = ("x", "y", "z", "vx", "vy", "vz", "mass")

    def __init__(self, x, y, z, vx, vy, vz, mass):
        self.x, self.y, self.z = x, y, z
        self.vx, self.vy, self.vz = vx, vy, vz
        self.mass = mass


def planet(x, y, z, vx, vy, vz, m):
    return Body(x, y, z, vx * DPY, vy * DPY, vz * DPY, m * SOLAR_MASS)


def make_bodies():
    planets = [
        planet(4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694, 0.00769901118419740425, -0.0000690460016972063023, 0.000954791938424326609),
        planet(8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726862411, 0.00499852801234917238, 0.0000230417297573763929, 0.000285885980666130812),
        planet(12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618, 0.00237847173959480950, -0.0000296589568540237556, 0.0000436624404335156298),
        planet(15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322, 0.00162824170038242295, -0.0000951592254519715870, 0.0000515138902046611451),
    ]
    # the Sun moving so that the momentum is 0 (the planets' momentum only)
    px = py = pz = 0.0
    for b in planets:
        px += b.vx * b.mass
        py += b.vy * b.mass
        pz += b.vz * b.mass
    sun = Body(0.0, 0.0, 0.0, 0.0 - px / SOLAR_MASS, 0.0 - py / SOLAR_MASS, 0.0 - pz / SOLAR_MASS, SOLAR_MASS)
    return [sun] + planets


def advance(bodies, pairs, dt):
    for b, o in pairs:
        dx = b.x - o.x
        dy = b.y - o.y
        dz = b.z - o.z
        d2 = dx * dx + dy * dy + dz * dz
        mag = dt / (d2 * math.sqrt(d2))
        b.vx -= dx * o.mass * mag
        b.vy -= dy * o.mass * mag
        b.vz -= dz * o.mass * mag
        o.vx += dx * b.mass * mag
        o.vy += dy * b.mass * mag
        o.vz += dz * b.mass * mag
    for b in bodies:
        b.x += dt * b.vx
        b.y += dt * b.vy
        b.z += dt * b.vz


def energy(bodies):
    e = 0.0
    for i, b in enumerate(bodies):
        e += 0.5 * b.mass * (b.vx * b.vx + b.vy * b.vy + b.vz * b.vz)
        for o in bodies[i + 1 :]:
            dx = b.x - o.x
            dy = b.y - o.y
            dz = b.z - o.z
            e -= b.mass * o.mass / math.sqrt(dx * dx + dy * dy + dz * dz)
    return e


def nano(e):
    return math.floor(e * 1000000000.0 + 0.5)


def main():
    bodies = make_bodies()
    pairs = [(bodies[i], bodies[j]) for i in range(len(bodies)) for j in range(i + 1, len(bodies))]
    e0 = nano(energy(bodies))
    for _ in range(STEPS):
        advance(bodies, pairs, 0.01)
    print(e0, nano(energy(bodies)))


main()
