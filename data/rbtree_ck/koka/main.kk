// rbtree_ck: the Perceus paper's rbtree-ck benchmark.  rbtree's red-black
// tree (Okasaki's insertion, as Koka's samples/basic/rbtree.kk writes it)
// from int keys to bools, the keys N-1, N-2, .., 0 inserted in that order
// (the value of key k is k % 10 == 0), but every FREQ-th tree made (the
// 0th, the FREQ-th, ..) kept in a list, newest first, so the old versions
// share nodes with the new ones and cannot be updated in place.  Prints
// the list's length, then the count of True values in its head (the
// newest kept) and in its last (the oldest).  Perceus copies the shared
// paths and reuses what is held once.
module main

val n = 1000000
val freq = 10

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

// (tree i made: key k = n-1-i inserted into t; every freq-th kept)
fun make-aux(i : int, t : tree, kept : list<tree>) : div list<tree>
  if i >= n then kept
  else
    val k = n - 1 - i
    val t1 = insert(t, k, k % 10 == 0)
    make-aux(i + 1, t1, if i % freq == 0 then Cons(t1, kept) else kept)

fun count(t : tree) : int
  t.fold(0) fn(k, v, r)
    if v then r + 1 else r

pub fun main()
  val kept = make-aux(0, Leaf, Nil)
  kept.length.println
  match kept
    Cons(t, _) -> t.count.println
    Nil -> ()
  match kept.last
    Just(t) -> t.count.println
    Nothing -> ()
