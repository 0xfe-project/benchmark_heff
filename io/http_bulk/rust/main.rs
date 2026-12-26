// http_bulk: M GETs of BASE/blob/SIZE, one after another, over one TCP
// connection kept alive (std has no HTTP client: a minimal HTTP/1.1 one,
// Content-Length bodies), each body read whole: the bodies' bytes added
// up, and of each its first, middle and last byte.
use std::io::{BufRead, BufReader, Read, Write};
use std::net::TcpStream;

struct Conn { r: BufReader<TcpStream>, host: String }

impl Conn {
    fn open(base: &str) -> Conn {
        let host = base.trim_start_matches("http://").split('/').next().unwrap().to_string();
        let s = TcpStream::connect(&host).expect("connect");
        s.set_nodelay(true).unwrap();
        Conn { r: BufReader::with_capacity(1 << 16, s), host }
    }
    fn get(&mut self, path: &str) -> Vec<u8> {
        write!(self.r.get_mut(), "GET {} HTTP/1.1\r\nHost: {}\r\n\r\n", path, self.host).unwrap();
        let mut line = String::new();
        self.r.read_line(&mut line).unwrap();
        if !line.starts_with("HTTP/1.1 200") { panic!("bad status: {}", line); }
        let mut len = 0usize;
        loop {
            line.clear();
            self.r.read_line(&mut line).unwrap();
            let l = line.trim_end();
            if l.is_empty() { break; }
            if let Some((k, v)) = l.split_once(':') {
                if k.eq_ignore_ascii_case("content-length") { len = v.trim().parse().unwrap(); }
            }
        }
        let mut body = vec![0u8; len];
        self.r.read_exact(&mut body).unwrap();
        body
    }
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    if a.len() < 4 { println!("main BASE M SIZE"); std::process::exit(1); }
    let m: usize = a[2].parse().unwrap();
    let path = format!("/blob/{}", a[3]);
    let mut c = Conn::open(&a[1]);
    let (mut bytes, mut sample) = (0usize, 0usize);
    for _ in 0..m {
        let b = c.get(&path);
        bytes += b.len();
        if !b.is_empty() { sample += b[0] as usize + b[b.len() / 2] as usize + b[b.len() - 1] as usize; }
    }
    println!("requests {} bytes {} sample {}", m, bytes, sample);
}
