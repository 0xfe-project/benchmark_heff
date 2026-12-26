// nbody: the benchmarks game's n-body (plain scalar version), STEPS steps of
// 0.01.  Prints the energy before and after, each as round(e * 1e9).
const STEPS: usize = 10_000_000;

#[derive(Clone, Copy)]
struct Body { x: f64, y: f64, z: f64, vx: f64, vy: f64, vz: f64, mass: f64 }

const PI: f64 = 3.141592653589793;
const DPY: f64 = 365.24;

fn solar_mass() -> f64 { 4.0 * PI * PI }

fn planet(x: f64, y: f64, z: f64, vx: f64, vy: f64, vz: f64, m: f64) -> Body {
    Body { x, y, z, vx: vx * DPY, vy: vy * DPY, vz: vz * DPY, mass: m * solar_mass() }
}

fn energy(bs: &[Body]) -> f64 {
    let mut e = 0.0;
    for i in 0..bs.len() {
        let b = bs[i];
        e += 0.5 * b.mass * (b.vx * b.vx + b.vy * b.vy + b.vz * b.vz);
        for o in &bs[i + 1..] {
            let (dx, dy, dz) = (b.x - o.x, b.y - o.y, b.z - o.z);
            e -= b.mass * o.mass / (dx * dx + dy * dy + dz * dz).sqrt();
        }
    }
    e
}

fn advance(bs: &mut [Body; 5], dt: f64) {
    for i in 0..5 {
        let (left, right) = bs.split_at_mut(i + 1);
        let b = &mut left[i];
        for o in right.iter_mut() {
            let (dx, dy, dz) = (b.x - o.x, b.y - o.y, b.z - o.z);
            let d2 = dx * dx + dy * dy + dz * dz;
            let mag = dt / (d2 * d2.sqrt());
            b.vx -= dx * o.mass * mag;
            b.vy -= dy * o.mass * mag;
            b.vz -= dz * o.mass * mag;
            o.vx += dx * b.mass * mag;
            o.vy += dy * b.mass * mag;
            o.vz += dz * b.mass * mag;
        }
    }
    for b in bs.iter_mut() {
        b.x += dt * b.vx;
        b.y += dt * b.vy;
        b.z += dt * b.vz;
    }
}

fn nano(e: f64) -> i64 { (e * 1000000000.0 + 0.5).floor() as i64 }

fn main() {
    let sm = solar_mass();
    let zero = Body { x: 0.0, y: 0.0, z: 0.0, vx: 0.0, vy: 0.0, vz: 0.0, mass: 0.0 };
    let mut bs = [
        zero,
        planet(4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694, 0.00769901118419740425, -0.0000690460016972063023, 0.000954791938424326609),
        planet(8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726862411, 0.00499852801234917238, 0.0000230417297573763929, 0.000285885980666130812),
        planet(12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618, 0.00237847173959480950, -0.0000296589568540237556, 0.0000436624404335156298),
        planet(15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322, 0.00162824170038242295, -0.0000951592254519715870, 0.0000515138902046611451),
    ];
    let (mut px, mut py, mut pz) = (0.0, 0.0, 0.0);
    for b in &bs[1..] {
        px += b.vx * b.mass;
        py += b.vy * b.mass;
        pz += b.vz * b.mass;
    }
    bs[0] = Body { x: 0.0, y: 0.0, z: 0.0, vx: 0.0 - px / sm, vy: 0.0 - py / sm, vz: 0.0 - pz / sm, mass: sm };
    let e0 = nano(energy(&bs));
    for _ in 0..STEPS {
        advance(&mut bs, 0.01);
    }
    println!("{} {}", e0, nano(energy(&bs)));
}
