// spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
// of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
// each sum over j in order; prints round(sqrt(u.v / v.v) * 1e9).
const N: usize = 2500;

fn a(i: usize, j: usize) -> f64 { 1.0 / ((i + j) * (i + j + 1) / 2 + i + 1) as f64 }

fn av(v: &[f64], out: &mut [f64]) {
    for (i, o) in out.iter_mut().enumerate() {
        *o = v.iter().enumerate().fold(0.0, |s, (j, x)| s + a(i, j) * x);
    }
}

fn atv(v: &[f64], out: &mut [f64]) {
    for (i, o) in out.iter_mut().enumerate() {
        *o = v.iter().enumerate().fold(0.0, |s, (j, x)| s + a(j, i) * x);
    }
}

fn atav(v: &[f64], out: &mut [f64], tmp: &mut [f64]) {
    av(v, tmp);
    atv(tmp, out);
}

fn main() {
    let (mut u, mut v, mut t) = (vec![1.0; N], vec![0.0; N], vec![0.0; N]);
    for _ in 0..10 {
        atav(&u, &mut v, &mut t);
        atav(&v, &mut u, &mut t);
    }
    let vbv: f64 = u.iter().zip(&v).fold(0.0, |s, (x, y)| s + x * y);
    let vv: f64 = v.iter().fold(0.0, |s, y| s + y * y);
    println!("{}", ((vbv / vv).sqrt() * 1000000000.0 + 0.5).floor() as i64);
}
