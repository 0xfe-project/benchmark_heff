// matmul: C = A x B, N x N matrices of f64, the naive O(N^3) product
// (loops i, k, j over rows of a flat Vec).  A(i,j) = (3i + 5j) % 17 - 8,
// B(i,j) = (7i + 2j) % 13 - 6: small integers, so every sum is exact.
// Prints the sum of C and C(N/2, N/3).
const N: usize = 1000;

fn main() {
    let a: Vec<f64> = (0..N * N).map(|x| ((3 * (x / N) + 5 * (x % N)) % 17) as f64 - 8.0).collect();
    let b: Vec<f64> = (0..N * N).map(|x| ((7 * (x / N) + 2 * (x % N)) % 13) as f64 - 6.0).collect();
    let mut c = vec![0.0f64; N * N];
    for (ci, ai) in c.chunks_exact_mut(N).zip(a.chunks_exact(N)) {
        for (&aik, bk) in ai.iter().zip(b.chunks_exact(N)) {
            for (x, &y) in ci.iter_mut().zip(bk) {
                *x += aik * y;
            }
        }
    }
    let sum: f64 = c.iter().sum();
    println!("sum {} center {}", sum as i64, c[(N / 2) * N + N / 3] as i64);
}
