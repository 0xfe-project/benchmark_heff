// rbtree: the Perceus paper's rbtree benchmark.  A red-black tree
// (Okasaki's insertion, as Koka's samples/basic/rbtree.kk writes it: ins
// with balance-left and balance-right, the root set black when it was red)
// from int keys to bools: the keys N-1, N-2, .., 0 inserted in that order,
// the value of key k being k % 10 == 0; then the nodes holding True counted
// by a fold.  Perceus reuses the unshared nodes in place.
module main

val n = 4200000

type color
  Red
  Black

type tree
  Node(color : color, left : tree, key : int, value : bool, right : tree)
  Leaf

fun tree/is-red(t : tree) : bool
  match t
    Node(Red) -> True
    _         -> False

fun balance-left(l : tree, k : int, v : bool, r : tree) : tree
  match l
    Node(_, Node(Red, lx, kx, vx, rx), ky, vy, ry)
      -> Node(Red, Node(Black, lx, kx, vx, rx), ky, vy, Node(Black, ry, k, v, r))
    Node(_, ly, ky, vy, Node(Red, lx, kx, vx, rx))
      -> Node(Red, Node(Black, ly, ky, vy, lx), kx, vx, Node(Black, rx, k, v, r))
    Node(_, lx, kx, vx, rx)
      -> Node(Black, Node(Red, lx, kx, vx, rx), k, v, r)
    Leaf -> Leaf

fun balance-right(l : tree, k : int, v : bool, r : tree) : tree
  match r
    Node(_, Node(Red, lx, kx, vx, rx), ky, vy, ry)
      -> Node(Red, Node(Black, l, k, v, lx), kx, vx, Node(Black, rx, ky, vy, ry))
    Node(_, lx, kx, vx, Node(Red, ly, ky, vy, ry))
      -> Node(Red, Node(Black, l, k, v, lx), kx, vx, Node(Black, ly, ky, vy, ry))
    Node(_, lx, kx, vx, rx)
      -> Node(Black, l, k, v, Node(Red, lx, kx, vx, rx))
    Leaf -> Leaf

fun ins(t : tree, k : int, v : bool) : tree
  match t
    Node(Red, l, kx, vx, r)
      -> if k < kx then Node(Red, ins(l, k, v), kx, vx, r)
         elif k == kx then Node(Red, l, k, v, r)
         else Node(Red, l, kx, vx, ins(r, k, v))
    Node(Black, l, kx, vx, r)
      -> if k < kx then (if is-red(l) then balance-left(ins(l, k, v), kx, vx, r)
                                      else Node(Black, ins(l, k, v), kx, vx, r))
         elif k == kx then Node(Black, l, k, v, r)
         elif is-red(r) then balance-right(l, kx, vx, ins(r, k, v))
         else Node(Black, l, kx, vx, ins(r, k, v))
    Leaf -> Node(Red, Leaf, k, v, Leaf)

fun set-black(t : tree) : tree
  match t
    Node(_, l, k, v, r) -> Node(Black, l, k, v, r)
    _ -> t

fun insert(t : tree, k : int, v : bool) : tree
  if is-red(t) then set-black(ins(t, k, v)) else ins(t, k, v)

fun fold(t : tree, acc : b, f : (int, bool, b) -> b) : b
  match t
    Node(_, l, k, v, r) -> fold(r, f(k, v, fold(l, acc, f)), f)
    Leaf                -> acc

// (the keys m-1, m-2, .., 0 inserted into t)
fun make-aux(m : int, t : tree) : div tree
  if m <= 0 then t
  else
    val k = m - 1
    make-aux(k, insert(t, k, k % 10 == 0))

fun count(t : tree) : int
  t.fold(0) fn(k, v, r)
    if v then r + 1 else r

pub fun main()
  make-aux(n, Leaf).count.println
