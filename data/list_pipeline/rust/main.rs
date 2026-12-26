// list_pipeline: iterator stages, each collected into a Vec of its own.
const N: i64 = 1000000;
const ROUNDS: i64 = 100;

fn main() {
    let mut total: i64 = 0;
    for r in 0..ROUNDS {
        let xs: Vec<i64> = (0..N).collect();
        let ys: Vec<i64> = xs.iter().map(|x| (x * x + r) % 1000003).collect();
        let zs: Vec<i64> = ys.into_iter().filter(|y| y % 3 != 0).collect();
        let ws: Vec<i64> = zs.iter().map(|z| z * 2 + 1).collect();
        total += ws.iter().sum::<i64>() + zs.len() as i64;
    }
    println!("total {}", total);
}
