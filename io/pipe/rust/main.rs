// pipe: stdin to stdout, a line at a time (BufRead::read_until,
// BufWriter): each line as "N\tLINE\n", N its number from 1, LINE with
// a-z made A-Z.
use std::io::{self, BufRead, BufWriter, Write};

fn main() {
    let stdin = io::stdin();
    let mut r = stdin.lock();
    let stdout = io::stdout();
    let mut w = BufWriter::with_capacity(1 << 16, stdout.lock());
    let mut line = Vec::new();
    let mut no: u64 = 0;
    loop {
        line.clear();
        if r.read_until(b'\n', &mut line).unwrap() == 0 { break; }
        if line.last() == Some(&b'\n') { line.pop(); }
        line.make_ascii_uppercase();
        no += 1;
        write!(w, "{}\t", no).unwrap();
        w.write_all(&line).unwrap();
        w.write_all(b"\n").unwrap();
    }
    w.flush().unwrap();
}
