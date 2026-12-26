// bigfile: read IN whole, sum its bytes and count newlines, write it to
// OUT, read OUT back and compare, remove OUT.
use std::fs;

fn main() {
    let a: Vec<String> = std::env::args().collect();
    if a.len() < 3 {
        println!("main IN OUT");
        std::process::exit(1);
    }
    let (inp, out) = (&a[1], &a[2]);
    let s = match fs::read(inp) {
        Ok(s) => s,
        Err(_) => { println!("cannot read {}", inp); std::process::exit(1) }
    };
    let mut sum: i64 = 0;
    let mut nl: i64 = 0;
    for &b in &s {
        sum += b as i64;
        nl += (b == b'\n') as i64;
    }
    let w = fs::write(out, &s);
    let back = fs::read(out);
    let _ = fs::remove_file(out);
    if w.is_err() {
        println!("cannot write {}", out);
        std::process::exit(1);
    }
    let copy = match back {
        Err(_) => "unread",
        Ok(b) => if b == s { "ok" } else { "differs" },
    };
    println!("bytes {} lines {} sum {} copy {}", s.len(), nl, sum, copy);
}
