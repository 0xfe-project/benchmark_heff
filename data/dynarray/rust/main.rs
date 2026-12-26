// dynarray: a Vec<u64> grown by push (no presizing), popped by pop.
const N: u64 = 20000000;

fn main() {
    let mut a: Vec<u64> = Vec::new();
    for i in 0..N {
        a.push(i * 2654435761 % 1000003);
    }
    for i in 1..a.len() {
        a[i] = (a[i] + a[i - 1]) % 1000003;
    }
    let (mut x, mut reads) = (7u64, 0u64);
    for _ in 0..N {
        x = x * 48271 % 2147483647;
        reads += a[(x % a.len() as u64) as usize];
    }
    let mut popped = 0u64;
    while a.len() as u64 > N / 2 {
        popped += a.pop().unwrap();
    }
    println!("len {}\nreads {}\npopped {}\nlast {}", a.len(), reads, popped, a[a.len() - 1]);
}
