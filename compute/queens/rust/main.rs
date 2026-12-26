// queens: the N queens' solutions counted by backtracking; the queens placed
// so far are a list of cons cells (the latest first, each in its caller's
// frame), each column of a row checked against all of them.
const N: i64 = 13;

struct Cell<'a> {
    head: i64,
    tail: Option<&'a Cell<'a>>,
}

fn safe(c: i64, mut d: i64, mut qs: Option<&Cell>) -> bool {
    while let Some(cell) = qs {
        let q = cell.head;
        if !(c != q && c - q != d && q - c != d) {
            return false;
        }
        qs = cell.tail;
        d += 1;
    }
    true
}

fn place(size: i64, row: i64, qs: Option<&Cell>) -> i64 {
    if row == size {
        return 1;
    }
    let mut acc = 0;
    for c in 0..size {
        if safe(c, 1, qs) {
            let cell = Cell { head: c, tail: qs };
            acc += place(size, row + 1, Some(&cell));
        }
    }
    acc
}

fn main() {
    println!("{}", place(std::hint::black_box(N), 0, None));
}
