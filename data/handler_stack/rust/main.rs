// handler_stack: the reader, the writer and the state are a context struct
// passed by &mut; the exception a Result.
const N: i64 = 30000000;

struct Ctx { k: i64, state: i64, told: i64 }

#[inline(never)]
fn guarded(s2: i64) -> Result<i64, i64> {
    if s2 % 13 == 0 { Err(s2) } else { Ok(1) }
}

#[inline(never)]
fn step(c: &mut Ctx, i: i64) -> i64 {
    let s2 = (c.state * c.k + i) % 1000003;
    c.state = s2;
    if s2 % 10 == 0 { c.told += s2; }
    match guarded(s2) { Ok(r) => r, Err(e) => -(e % 5) }
}

fn main() {
    let mut c = Ctx { k: 7, state: 1, told: 0 };
    let mut acc = 0;
    for i in 0..N { acc += step(&mut c, i); }
    println!("acc {}\nstate {}\ntold {}", acc, c.state, c.told);
}
