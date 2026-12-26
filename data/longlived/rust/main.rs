// longlived: a heap of many small long-lived objects: 1M records (id, a
// name String of its own, a score) live for the whole run, each a Box, and
// 10 passes each replace every record by a new Box (the same id, the name
// moved over, the score rehashed) -- 10M records made and dropped while
// the 1M others live.  Prints the count, the names' total length and the
// scores' sum.
const N: usize = 1000000;
const PASSES: usize = 10;

struct Rec { id: usize, name: String, score: usize }

fn main() {
    let mut x: usize = 42;
    let mut recs: Vec<Box<Rec>> = (0..N)
        .map(|i| { x = x * 48271 % 2147483647; Box::new(Rec { id: i, name: format!("item{}", i), score: x % 1000 }) })
        .collect();
    for p in 0..PASSES {
        for (i, slot) in recs.iter_mut().enumerate() {
            let name = std::mem::take(&mut slot.name);
            *slot = Box::new(Rec { id: slot.id, name, score: (slot.score * 31 + i + p) % 1000003 });
        }
    }
    let names: usize = recs.iter().map(|r| r.name.len()).sum();
    let sum: usize = recs.iter().map(|r| r.score).sum();
    let _ = recs.iter().map(|r| r.id).max();
    println!("records {} names {} checksum {}", N, names, sum);
}
