// product_early: the product of a list [N, N-1, ..., 1, 0] (an immutable
// cons list, Option<Box<Cons>>, built once) by non-tail recursion,
// abandoned at the 0: done(0) is an Err returned up through every frame
// (`?`).  R times, each answer plus r summed.
const N: i64 = 10000;
const R: i64 = 10000;

struct Cons {
    head: i64,
    tail: List,
}

type List = Option<Box<Cons>>;

#[inline(never)]
fn product(xs: &List) -> Result<i64, i64> {
    match xs {
        None => Ok(1),
        Some(c) => {
            if c.head == 0 {
                Err(0)
            } else {
                Ok(c.head * product(&c.tail)?)
            }
        }
    }
}

fn main() {
    let mut xs: List = None;
    for i in 0..=N {
        xs = Some(Box::new(Cons { head: i, tail: xs }));
    }
    let mut total: i64 = 0;
    for r in 0..R {
        let v = match product(&xs) { Ok(v) => v, Err(v) => v };
        total += v + r;
    }
    println!("{}", total);
    std::mem::forget(xs);
}
