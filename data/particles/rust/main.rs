// particles: a Vec of structs, updated in place.
const COUNT: i64 = 1000;
const STEPS: usize = 400000;

struct P { x: i64, y: i64, vx: i64, vy: i64, hits: i64 }

fn main() {
    let mut ps: Vec<P> = (0..COUNT)
        .map(|k| P { x: k * 7919 % 100000, y: k * 104729 % 100000, vx: k % 201 - 100, vy: k % 151 - 75, hits: 0 })
        .collect();
    for _ in 0..STEPS {
        for p in ps.iter_mut() {
            p.vy -= 1;
            p.x += p.vx;
            p.y += p.vy;
            if p.x < 0 { p.x = -p.x; p.vx = -p.vx; p.hits += 1; }
            else if p.x >= 100000 { p.x = 199998 - p.x; p.vx = -p.vx; p.hits += 1; }
            if p.y < 0 { p.y = -p.y; p.vy = (-p.vy) * 9 / 10; p.hits += 1; }
        }
    }
    let s: i64 = ps.iter().map(|p| p.x + 3 * p.y + 7 * p.hits + p.vx.abs() + p.vy.abs()).sum();
    println!("check {}", s);
}
