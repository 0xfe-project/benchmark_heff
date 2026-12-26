// lines: wc and grep at once, a line at a time (BufRead::read_until):
// each line's words (runs of bytes other than space and tab), and
// whether "heff" is in it.
use std::fs::File;
use std::io::{BufRead, BufReader};

fn main() {
    let a: Vec<String> = std::env::args().collect();
    if a.len() < 2 {
        println!("main FILE");
        std::process::exit(1);
    }
    let f = File::open(&a[1]).unwrap_or_else(|_| { println!("cannot read {}", a[1]); std::process::exit(1) });
    let mut r = BufReader::with_capacity(1 << 16, f);
    let mut line = Vec::new();
    let (mut lines, mut words, mut bytes, mut matches) = (0u64, 0u64, 0u64, 0u64);
    loop {
        line.clear();
        let n = r.read_until(b'\n', &mut line).unwrap();
        if n == 0 { break; }
        bytes += n as u64;
        let mut l = &line[..];
        if l.last() == Some(&b'\n') { lines += 1; l = &l[..l.len() - 1]; }
        let mut inw = false;
        for &c in l {
            if c == b' ' || c == b'\t' { inw = false; } else { if !inw { words += 1; } inw = true; }
        }
        if l.windows(4).any(|w| w == b"heff") { matches += 1; }
    }
    println!("lines {} words {} bytes {} match {}", lines, words, bytes, matches);
}
