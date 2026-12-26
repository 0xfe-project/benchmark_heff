// tree_explore: every root-to-leaf path of a tree of depth N (its subtrees
// shared, make(n) = Node(t, n, t) with t = make(n-1)) explored with two
// effects: `choose` (a bool: left or right) and a state (get/put of an
// int).  At each node: b = choose(); put(operator(get(), v)); operator(v,
// explore of the subtree b chose).  A leaf gives the state.  The choice's
// handler (`paths`) resumes each choose twice (multi-shot), with True and
// then False, and appends the two lists; the state's handler (a local var)
// is outside it, so the state is not restored between the branches.  10
// rounds, each putting the maximum of the paths.
module main

val n = 21

type tree
  Leaf
  Node(l : tree, v : int, r : tree)

fun operator(x : int, y : int) : int
  abs(x - 503 * y + 37) % 1009

fun make(k : int) : div tree
  if k == 0 then Leaf
  else
    val t = make(k - 1)
    Node(t, k, t)

effect choice
  ctl choose() : bool

effect cell
  fun get() : int
  fun put(x : int) : ()

fun explore(t : tree) : <choice,cell,div> int
  match t
    Leaf -> get()
    Node(l, v, r) ->
      val b = choose()
      val s = get()
      put(operator(s, v))
      operator(v, explore(if b then l else r))

fun paths(t : tree) : <cell,div> list<int>
  with handler
    return(x) [x]
    ctl choose() resume(True) ++ resume(False)
  explore(t)

fun maximum(m : int, xs : list<int>) : int
  match xs
    Nil -> m
    Cons(x, rest) -> maximum(if x > m then x else m, rest)

fun stateful(init : int, action : () -> <cell|e> a) : e a
  var s := init
  with handler
    fun get() s
    fun put(x) s := x
  action()

pub fun main()
  val tree = make(n)
  val result = stateful(0)
    for(1, 10) fn(_)
      match paths(tree)
        Cons(x, xs) -> put(maximum(x, xs))
        Nil -> ()
    get()
  println(result.show)
