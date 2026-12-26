// fannkuch: the benchmarks game's fannkuch-redux, sequential: every
// permutation of 0..N-1 (in the game's order), each one's flips counted;
// the checksum (flips added for even permutations, subtracted for odd) and
// the most flips.
const N: usize = 10;

fn main() {
    let mut perm1: [usize; N] = std::array::from_fn(|i| i);
    let mut count = [0usize; N];
    let (mut maxflips, mut checksum, mut permcount, mut r) = (0i32, 0i32, 0u64, N);
    loop {
        while r != 1 {
            count[r - 1] = r;
            r -= 1;
        }
        let mut perm = perm1;
        let mut flips = 0;
        loop {
            let k = perm[0];
            if k == 0 { break; }
            perm[..=k].reverse();
            flips += 1;
        }
        maxflips = maxflips.max(flips);
        checksum += if permcount % 2 == 0 { flips } else { -flips };
        loop {
            if r == N {
                println!("{}\nPfannkuchen({}) = {}", checksum, N, maxflips);
                return;
            }
            perm1[..=r].rotate_left(1);
            count[r] -= 1;
            if count[r] > 0 { break; }
            r += 1;
        }
        permcount += 1;
    }
}
