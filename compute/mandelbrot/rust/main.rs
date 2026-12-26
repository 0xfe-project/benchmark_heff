// mandelbrot: the escape time of each point of a SIZE x SIZE grid over
// [-1.5, 0.5] x [-1, 1], at most MAXITER iterations of z = z^2 + c while
// |z|^2 <= 4, on f64; prints the sum of the iteration counts.
const SIZE: i32 = 1600;
const MAXITER: i32 = 200;

fn escape(cr: f64, ci: f64) -> i32 {
    let (mut zr, mut zi, mut tr, mut ti) = (0.0f64, 0.0f64, 0.0f64, 0.0f64);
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

fn main() {
    let mut acc: i64 = 0;
    for y in 0..SIZE {
        let ci = 2.0 * y as f64 / SIZE as f64 - 1.0;
        for x in 0..SIZE {
            let cr = 2.0 * x as f64 / SIZE as f64 - 1.5;
            acc += escape(cr, ci) as i64;
        }
    }
    println!("{}", acc);
}
