// sort: the library's sorts (sort_unstable, sort_unstable_by) of 1M ints,
// 300k strings ("s" and a number, by bytes) and 500k records (by key, then
// id descending), all drawn from one MINSTD stream (x = x * 48271 %
// 2147483647, from 42).  Each sorted sequence's checksum: the sum of
// (rank + 1) * value mod 1e9+7 (a string's value its number, a record's
// its id).
const NI: usize = 1000000;
const NS: usize = 300000;
const NR: usize = 500000;
const M: u64 = 1000000007;

struct Rec { key: u32, id: u32 }

fn main() {
    let mut x: u64 = 42;
    let mut next = || { x = x * 48271 % 2147483647; x };
    let mut ints: Vec<u32> = (0..NI).map(|_| next() as u32).collect();
    let mut strs: Vec<String> = (0..NS).map(|_| format!("s{}", next())).collect();
    let mut recs: Vec<Rec> = (0..NR).map(|i| Rec { key: (next() % 1000) as u32, id: i as u32 }).collect();
    ints.sort_unstable();
    strs.sort_unstable();
    recs.sort_unstable_by(|a, b| a.key.cmp(&b.key).then(b.id.cmp(&a.id)));
    let ci = ints.iter().enumerate().fold(0, |c, (i, &v)| (c + (i as u64 + 1) * v as u64) % M);
    let cs = strs.iter().enumerate().fold(0, |c, (i, s)| (c + (i as u64 + 1) * s[1..].parse::<u64>().unwrap()) % M);
    let cr = recs.iter().enumerate().fold(0, |c, (i, r)| (c + (i as u64 + 1) * r.id as u64) % M);
    println!("ints {}\nstrings {}\nrecords {}", ci, cs, cr);
}
