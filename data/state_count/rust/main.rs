// state_count: the state is a local mutable variable.
const N: i64 = 80000000;

fn main() {
    let mut s: i64 = 1;
    for i in 0..N {
        s = (s * 31 + i) % 1000003;
    }
    println!("state {}", s);
}
