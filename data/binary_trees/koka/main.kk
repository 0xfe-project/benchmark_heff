// binary_trees: the Benchmarks Game binary-trees, one thread, max depth 18:
// a data type, allocated and freed by Perceus reference counting.
module main

type tree
  Leaf
  Node(l : tree, r : tree)

val max-depth = 18

fun make(d : int) : div tree
  if d == 0 then Node(Leaf, Leaf) else Node(make(d - 1), make(d - 1))

fun check(t : tree) : int
  match t
    Leaf -> 0
    Node(l, r) -> 1 + check(l) + check(r)

// the checks of `iters` fresh trees of depth d
fun sum-checks(iters : int, d : int) : div int
  var c := 0
  for(1, iters) fn(_)
    c := c + check(make(d))
  c

pub fun main() : <console,div> ()
  println("stretch tree of depth " ++ (max-depth + 1).show ++ "\t check: " ++ check(make(max-depth + 1)).show)
  val long = make(max-depth)
  var d := 4
  while { d <= max-depth }
    val iters = exp2(max-depth - d + 4)
    val c = sum-checks(iters, d)
    println(iters.show ++ "\t trees of depth " ++ d.show ++ "\t check: " ++ c.show)
    d := d + 2
  println("long lived tree of depth " ++ max-depth.show ++ "\t check: " ++ check(long).show)
