// parsing_dollars: a parser of lines of '$'s reading characters made on
// demand by a feeder struct (its i, j: for i in 1..N, a '\n' then i
// '$'s, then one more '\n'); each line's count emitted to a summer
// struct; read gives None for stop, which leaves the parse loop.
const N: i64 = 30000;

struct Feeder {
    n: i64,
    i: i64,
    j: i64,
}

impl Feeder {
    #[inline(never)]
    fn read(&mut self) -> Option<u8> {
        if self.i > self.n {
            return None; // stop
        }
        if self.j == 0 {
            self.i += 1;
            self.j = self.i;
            return Some(b'\n');
        }
        self.j -= 1;
        Some(b'$')
    }
}

struct Summer {
    sum: i64,
}

impl Summer {
    #[inline(never)]
    fn emit(&mut self, a: i64) {
        self.sum += a;
    }
}

fn parse(f: &mut Feeder, s: &mut Summer) {
    let mut a = 0;
    loop {
        match f.read() {
            Some(b'$') => a += 1,
            Some(b'\n') => {
                s.emit(a);
                a = 0;
            }
            _ => return,
        }
    }
}

fn main() {
    let mut f = Feeder { n: N, i: 0, j: 0 };
    let mut s = Summer { sum: 0 };
    parse(&mut f, &mut s);
    println!("{}", s.sum);
}
