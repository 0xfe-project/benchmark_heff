// str_concat: write! into a String for s; fields as &str slices; t by join.
use std::fmt::Write;
const N: u64 = 10000000;

fn main() {
    let mut s = String::new();
    for i in 0..N {
        write!(s, "{},", (i * 7919) % 1000003).unwrap();
    }
    let mut fields: Vec<&str> = Vec::new();
    let mut h: u64 = 0;
    let bytes = s.as_bytes();
    let mut start = 0;
    for i in 0..bytes.len() {
        if bytes[i] == b',' {
            let f = &s[start..i];
            h = (h * 31 + f.len() as u64 + f.as_bytes()[0] as u64) % 1000000007;
            fields.push(f);
            start = i + 1;
        }
    }
    fields.reverse();
    let t = fields.join(";");
    let tb = t.as_bytes();
    let sample: u64 = (0..tb.len()).step_by(1000).map(|i| tb[i] as u64).sum();
    println!("len_s {}\nfields {}\nhash {}\nlen_t {}\nsample {}", s.len(), fields.len(), h, t.len(), sample);
}
