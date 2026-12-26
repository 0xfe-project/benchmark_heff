// simplify: random expression trees (constants, x, +, -, *, negation;
// drawn from MINSTD, x = x * 48271 % 2147483647 from 42), each one's
// derivative by x (raw, sharing its subtrees), then that simplified bottom
// up by rewriting (constant folding mod 1000003, x+0, x*1, x*0, --x); the
// sizes of the three and the simplified one's value at x = 3 summed over
// the trees.  Nodes a data type (refcounted by Perceus), matched; the
// generator's seed a mutable reference.
module main

type expr
  Const(c : int)
  X
  Add(a : expr, b : expr)
  Sub(a : expr, b : expr)
  Mul(a : expr, b : expr)
  Neg(a : expr)

val m = 1000003
val trees = 3000
val depth = 14

fun next(seed : ref<h,int>) : st<h> int
  val x = (!seed * 48271) % 2147483647
  seed := x
  x

fun gen(d : int, seed : ref<h,int>) : <st<h>,div> expr
  val x = next(seed)
  if d == 0 || x % 6 == 0 then
    val y = next(seed)
    if y % 3 == 0 then X else Const(y % 10)
  else
    val op = x % 4
    if op == 0 then Neg(gen(d - 1, seed))
    else
      val a = gen(d - 1, seed)
      val b = gen(d - 1, seed)
      if op == 1 then Add(a, b) elif op == 2 then Sub(a, b) else Mul(a, b)

fun deriv(t : expr) : expr
  match t
    Const -> Const(0)
    X -> Const(1)
    Add(a, b) -> Add(deriv(a), deriv(b))
    Sub(a, b) -> Sub(deriv(a), deriv(b))
    Mul(a, b) -> Add(Mul(deriv(a), b), Mul(a, deriv(b)))
    Neg(a) -> Neg(deriv(a))

fun add(a : expr, b : expr) : expr
  match (a, b)
    (Const(x), Const(y)) -> Const((x + y) % m)
    (Const(0), _) -> b
    (_, Const(0)) -> a
    _ -> Add(a, b)

fun sub(a : expr, b : expr) : expr
  match (a, b)
    (Const(x), Const(y)) -> Const((((x - y) % m) + m) % m)
    (_, Const(0)) -> a
    _ -> Sub(a, b)

fun mul(a : expr, b : expr) : expr
  match (a, b)
    (Const(x), Const(y)) -> Const((x * y) % m)
    (Const(0), _) -> Const(0)
    (_, Const(0)) -> Const(0)
    (Const(1), _) -> b
    (_, Const(1)) -> a
    _ -> Mul(a, b)

fun neg(a : expr) : expr
  match a
    Const(x) -> Const((m - x) % m)
    Neg(y) -> y
    _ -> Neg(a)

fun simplify(t : expr) : expr
  match t
    Add(a, b) -> add(simplify(a), simplify(b))
    Sub(a, b) -> sub(simplify(a), simplify(b))
    Mul(a, b) -> mul(simplify(a), simplify(b))
    Neg(a) -> neg(simplify(a))
    _ -> t

fun size(t : expr) : int
  match t
    Add(a, b) -> 1 + size(a) + size(b)
    Sub(a, b) -> 1 + size(a) + size(b)
    Mul(a, b) -> 1 + size(a) + size(b)
    Neg(a) -> 1 + size(a)
    _ -> 1

fun value(t : expr) : int
  match t
    Const(c) -> c
    X -> 3
    Add(a, b) -> (value(a) + value(b)) % m
    Sub(a, b) -> (((value(a) - value(b)) % m) + m) % m
    Mul(a, b) -> (value(a) * value(b)) % m
    Neg(a) -> (m - value(a)) % m

pub fun main()
  val seed = ref(42)
  var se := 0
  var sd := 0
  var ss := 0
  var ev := 0
  for(1, trees) fn(_)
    val t = gen(depth, seed)
    val d = deriv(t)
    val s = simplify(d)
    se := se + size(t)
    sd := sd + size(d)
    ss := ss + size(s)
    ev := (ev + value(s)) % m
  println("trees " ++ trees.show ++ " sizes " ++ se.show ++ " " ++ sd.show ++ " " ++ ss.show ++ " eval " ++ ev.show)
