// nqueens_amb: the N queens' solutions counted, the direct version of the
// amb (pick/fail) program: for each column, each row 1..N in order is
// picked and checked against the queens placed so far (a cons list of
// cells borrowed from the callers' frames, the latest first); a solution
// counts 1, a failed check 0.
const N: i64 = 13;

struct Cell<'a> {
    head: i64,
    tail: Option<&'a Cell<'a>>,
}

fn safe(queen: i64, mut diag: i64, mut xs: Option<&Cell>) -> bool {
    while let Some(c) = xs {
        let q = c.head;
        if !(queen != q && queen != q + diag && queen != q - diag) {
            return false;
        }
        xs = c.tail;
        diag += 1;
    }
    true
}

fn place(size: i64, column: i64, rest: Option<&Cell>) -> i64 {
    if column == 0 {
        return 1;
    }
    let mut acc = 0;
    for i in 1..=size {
        if safe(i, 1, rest) {
            let cell = Cell { head: i, tail: rest };
            acc += place(size, column - 1, Some(&cell));
        }
    }
    acc
}

fn main() {
    println!("{}", place(N, N, None));
}
