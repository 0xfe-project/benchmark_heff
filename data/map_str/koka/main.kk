// map_str: as map_int, but the keys are the strings "k" ++ decimal(x % 2M):
// a persistent AVL tree written here (Koka's std has no map; OCaml Map's
// algorithm), string keys compared by bytes (std cmp); 1M inserts then 1M
// lookups.  The map is passed along uniquely (rebalanced in place).
module main

val n = 1000000

// ---- a persistent AVL map, OCaml Map's algorithm (std has no map) ----

type tmap<v>
  Empty
  Node(l : tmap<v>, k : string, v : v, r : tmap<v>, h : int)

fun height(t : tmap<v>) : int
  match t
    Empty -> 0
    Node(_, _, _, _, h) -> h

fun create(l : tmap<v>, k : string, v : v, r : tmap<v>) : tmap<v>
  Node(l, k, v, r, max(height(l), height(r)) + 1)

fun bal(l : tmap<v>, k : string, v : v, r : tmap<v>) : tmap<v>
  val hl = height(l)
  val hr = height(r)
  if hl > hr + 2 then
    match l
      Node(ll, lk, lv, lr, _) ->
        if height(ll) >= height(lr) then create(ll, lk, lv, create(lr, k, v, r))
        else match lr
          Node(lrl, lrk, lrv, lrr, _) -> create(create(ll, lk, lv, lrl), lrk, lrv, create(lrr, k, v, r))
          Empty -> create(l, k, v, r)
      Empty -> create(l, k, v, r)
  elif hr > hl + 2 then
    match r
      Node(rl, rk, rv, rr, _) ->
        if height(rr) >= height(rl) then create(create(l, k, v, rl), rk, rv, rr)
        else match rl
          Node(rll, rlk, rlv, rlr, _) -> create(create(l, k, v, rll), rlk, rlv, create(rlr, rk, rv, rr))
          Empty -> create(l, k, v, r)
      Empty -> create(l, k, v, r)
  else Node(l, k, v, r, (if hl >= hr then hl + 1 else hr + 1))

fun add(t : tmap<v>, x : string, d : v) : tmap<v>
  match t
    Empty -> Node(Empty, x, d, Empty, 1)
    Node(l, k, v, r, h) ->
      val c = cmp(x, k)
      if c == Eq then Node(l, x, d, r, h)
      elif c == Lt then bal(add(l, x, d), k, v, r)
      else bal(l, k, v, add(r, x, d))

fun find(t : tmap<v>, x : string) : maybe<v>
  match t
    Empty -> Nothing
    Node(l, k, v, r, _) ->
      val c = cmp(x, k)
      if c == Eq then Just(v) elif c == Lt then find(l, x) else find(r, x)

fun mem(t : tmap<v>, x : string) : bool
  match t
    Empty -> False
    Node(l, k, _, r, _) ->
      val c = cmp(x, k)
      if c == Eq then True elif c == Lt then mem(l, x) else mem(r, x)

fun min-binding(t : tmap<v>, dk : string, dv : v) : (string, v)
  match t
    Empty -> (dk, dv)
    Node(Empty, k, v, _, _) -> (k, v)
    Node(l, k, v, _, _) -> min-binding(l, k, v)

fun remove-min(t : tmap<v>) : tmap<v>
  match t
    Empty -> Empty
    Node(Empty, _, _, r, _) -> r
    Node(l, k, v, r, _) -> bal(remove-min(l), k, v, r)

fun merge(t1 : tmap<v>, t2 : tmap<v>) : tmap<v>
  match t1
    Empty -> t2
    _ -> match t2
      Empty -> t1
      Node(_, k2, v2, _, _) ->
        val (k, v) = min-binding(t2, k2, v2)
        bal(t1, k, v, remove-min(t2))

fun remove(t : tmap<v>, x : string) : tmap<v>
  match t
    Empty -> Empty
    Node(l, k, v, r, _) ->
      val c = cmp(x, k)
      if c == Eq then merge(l, r)
      elif c == Lt then bal(remove(l, x), k, v, r)
      else bal(l, k, v, remove(r, x))

fun cardinal(t : tmap<v>) : int
  match t
    Empty -> 0
    Node(l, _, _, r, _) -> cardinal(l) + 1 + cardinal(r)

fun fold(t : tmap<v>, acc : a, f : (string, v, a) -> a) : a
  match t
    Empty -> acc
    Node(l, k, v, r, _) -> fold(r, f(k, v, fold(l, acc, f)), f)

fun key(x : int) : string
  "k" ++ (x % (2 * n)).show

fun inserts(i : int, x : int, m : tmap<int>) : div (int, tmap<int>)
  if i == n then (x, m)
  else
    val x2 = (x * 48271) % 2147483647
    inserts(i + 1, x2, add(m, key(x2), i))

fun lookups(i : int, x : int, m : tmap<int>, hits : int, sum : int) : div (int, int)
  if i == n then (hits, sum)
  else
    val x2 = (x * 48271) % 2147483647
    match find(m, key(x2))
      Just(v) -> lookups(i + 1, x2, m, hits + 1, sum + v)
      Nothing -> lookups(i + 1, x2, m, hits, sum)

pub fun main()
  val (x, m) = inserts(0, 42, Empty)
  val (hits, sum) = lookups(0, x, m, 0, 0)
  println("size " ++ cardinal(m).show)
  println("hits " ++ hits.show)
  println("sum " ++ sum.show)
