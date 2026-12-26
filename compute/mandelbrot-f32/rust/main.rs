// mandelbrot-f32: mandelbrot's escape times on f32 over a SIZE x SIZE grid
// of [-1.5, 0.5] x [-1, 1], at most MAXITER iterations; prints the sum of
// the iteration counts.
const SIZE: i32 = 1600;
const MAXITER: i32 = 200;

fn escape(cr: f32, ci: f32) -> i32 {
    let (mut zr, mut zi, mut tr, mut ti) = (0.0f32, 0.0f32, 0.0f32, 0.0f32);
    let mut i = 0;
    while i < MAXITER && tr + ti <= 4.0 {
        zi = 2.0 * zr * zi + ci;
        zr = tr - ti + cr;
        tr = zr * zr;
        ti = zi * zi;
        i += 1;
    }
    i
}

fn coord(k: i32, off: f32) -> f32 {
    2.0 * k as f32 / SIZE as f32 - off
}

fn main() {
    let mut acc: i64 = 0;
    for y in 0..SIZE {
        let ci = coord(y, 1.0);
        for x in 0..SIZE {
            acc += escape(coord(x, 1.5), ci) as i64;
        }
    }
    println!("{}", acc);
}
