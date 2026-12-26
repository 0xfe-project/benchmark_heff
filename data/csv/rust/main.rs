// csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
// may be quoted, "" a quote inside) parsed by a hand-written RFC 4180
// state machine (std has no CSV), and per city: rows, the sum of the
// amounts (in cents), the sum of the quantities and the largest amount;
// the cities in byte order (a BTreeMap).
use std::borrow::Cow;
use std::collections::BTreeMap;

#[derive(Default)]
struct City { rows: u64, cents: u64, qty: u64, max: u64 }

fn number(s: &[u8]) -> u64 {
    s.iter().filter(|&&c| c != b'.').fold(0, |n, &c| n * 10 + (c - b'0') as u64)
}

fn main() {
    let s = std::fs::read("input.csv").unwrap_or_else(|_| { println!("no input.csv"); std::process::exit(1) });
    let n = s.len();
    let mut i = s.iter().position(|&c| c == b'\n').unwrap() + 1;
    let mut cities: BTreeMap<Vec<u8>, City> = BTreeMap::new();
    let mut rows = 0;
    let mut field: Vec<Cow<[u8]>> = Vec::with_capacity(8);
    while i < n {
        field.clear();
        loop {
            if s[i] == b'"' {
                let mut v = Vec::new();
                i += 1;
                loop {
                    if s[i] == b'"' {
                        if s[i + 1] == b'"' { v.push(b'"'); i += 2; continue; }
                        i += 1;
                        break;
                    }
                    v.push(s[i]);
                    i += 1;
                }
                field.push(Cow::Owned(v));
            } else {
                let st = i;
                while i < n && s[i] != b',' && s[i] != b'\n' { i += 1; }
                field.push(Cow::Borrowed(&s[st..i]));
            }
            if i >= n || s[i] == b'\n' { i += 1; break; }
            i += 1;
        }
        rows += 1;
        let (cents, qty) = (number(&field[3]), number(&field[4]));
        let c = match cities.get_mut(field[2].as_ref()) {
            Some(c) => c,
            None => cities.entry(field[2].to_vec()).or_default(),
        };
        c.rows += 1;
        c.cents += cents;
        c.qty += qty;
        c.max = c.max.max(cents);
    }
    let mut out = format!("rows {}\n", rows);
    for (k, c) in &cities {
        out += &format!("{} {} {} {} {}\n", String::from_utf8_lossy(k), c.rows, c.cents, c.qty, c.max);
    }
    print!("{}", out);
}
