// cfold: the Perceus paper's cfold benchmark (Koka's test/bench/koka/cfold.kk).
// An expression tree made by mk(D, 1), evaluated (Var as 0); then
// reassociated (the sums and products made right-leaning chains), constant
// folded bottom up, and evaluated again.  Prints both values.  Each pass
// consumes its tree, so Perceus reuses its nodes in place.
module main

val d = 21

type expr
  Var(name : int)
  Val(value : int)
  Add(left : expr, right : expr)
  Mul(left : expr, right : expr)

fun mk-expr(n : int, v : int) : div expr
  if n == 0 then (if v == 0 then Var(1) else Val(v))
  else Add(mk-expr(n - 1, v + 1), mk-expr(n - 1, max(v - 1, 0)))

fun append-add(e0 : expr, e3 : expr) : expr
  match e0
    Add(e1, e2) -> Add(e1, append-add(e2, e3))
    _           -> Add(e0, e3)

fun append-mul(e0 : expr, e3 : expr) : expr
  match e0
    Mul(e1, e2) -> Mul(e1, append-mul(e2, e3))
    _           -> Mul(e0, e3)

fun reassoc(e : expr) : expr
  match e
    Add(e1, e2) -> append-add(reassoc(e1), reassoc(e2))
    Mul(e1, e2) -> append-mul(reassoc(e1), reassoc(e2))
    _           -> e

fun cfold(e : expr) : expr
  match e
    Add(e1, e2) ->
      val e1' = cfold(e1)
      val e2' = cfold(e2)
      match e1'
        Val(a) -> match e2'
          Val(b)         -> Val(a + b)
          Add(f, Val(b)) -> Add(Val(a + b), f)
          Add(Val(b), f) -> Add(Val(a + b), f)
          _              -> Add(e1', e2')
        _ -> Add(e1', e2')
    Mul(e1, e2) ->
      val e1' = cfold(e1)
      val e2' = cfold(e2)
      match e1'
        Val(a) -> match e2'
          Val(b)         -> Val(a * b)
          Mul(f, Val(b)) -> Mul(Val(a * b), f)
          Mul(Val(b), f) -> Mul(Val(a * b), f)
          _              -> Mul(e1', e2')
        _ -> Mul(e1', e2')
    _ -> e

fun eval(e : expr) : int
  match e
    Var  -> 0
    Val(v) -> v
    Add(l, r) -> eval(l) + eval(r)
    Mul(l, r) -> eval(l) * eval(r)

pub fun main()
  val e = mk-expr(d, 1)
  eval(e).println
  e.reassoc.cfold.eval.println
