// persistent_map: a persistent (path-copying) AVL map int -> int written
// here (Koka's std has no map; OCaml Map's algorithm), nodes shared between
// versions and refcounted by Perceus: 300k inserts of MINSTD keys x % 1M
// (x = x * 48271 % 2147483647, from 42), the version kept, then 150k
// deletes; 300k more keys looked up in both versions.  Prints both sizes,
// both hit counts and the sum of the last version's values.
module main

val n = 300000

// ---- a persistent AVL map, OCaml Map's algorithm (std has no map) ----

type tmap<v>
  Empty
  Node(l : tmap<v>, k : int, v : v, r : tmap<v>, h : int)

fun height(t : tmap<v>) : int
  match t
    Empty -> 0
    Node(_, _, _, _, h) -> h

fun create(l : tmap<v>, k : int, v : v, r : tmap<v>) : tmap<v>
  Node(l, k, v, r, max(height(l), height(r)) + 1)

fun bal(l : tmap<v>, k : int, v : v, r : tmap<v>) : tmap<v>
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

fun add(t : tmap<v>, x : int, d : v) : tmap<v>
  match t
    Empty -> Node(Empty, x, d, Empty, 1)
    Node(l, k, v, r, h) ->
      val c = cmp(x, k)
      if c == Eq then Node(l, x, d, r, h)
      elif c == Lt then bal(add(l, x, d), k, v, r)
      else bal(l, k, v, add(r, x, d))

fun find(t : tmap<v>, x : int) : maybe<v>
  match t
    Empty -> Nothing
    Node(l, k, v, r, _) ->
      val c = cmp(x, k)
      if c == Eq then Just(v) elif c == Lt then find(l, x) else find(r, x)

fun mem(t : tmap<v>, x : int) : bool
  match t
    Empty -> False
    Node(l, k, _, r, _) ->
      val c = cmp(x, k)
      if c == Eq then True elif c == Lt then mem(l, x) else mem(r, x)

fun min-binding(t : tmap<v>, dk : int, dv : v) : (int, v)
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

fun remove(t : tmap<v>, x : int) : tmap<v>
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

fun fold(t : tmap<v>, acc : a, f : (int, v, a) -> a) : a
  match t
    Empty -> acc
    Node(l, k, v, r, _) -> fold(r, f(k, v, fold(l, acc, f)), f)

fun next(x : int) : int
  (x * 48271) % 2147483647

fun inserts(i : int, x : int, m : tmap<int>) : div (int, tmap<int>)
  if i == n then (x, m)
  else
    val x2 = next(x)
    inserts(i + 1, x2, add(m, x2 % 1000000, i))

fun removes(i : int, x : int, m : tmap<int>) : div (int, tmap<int>)
  if i > n / 2 then (x, m)
  else
    val x2 = next(x)
    removes(i + 1, x2, remove(m, x2 % 1000000))

fun lookups(i : int, x : int, v1 : tmap<int>, v2 : tmap<int>, h1 : int, h2 : int) : div (int, int)
  if i > n then (h1, h2)
  else
    val x2 = next(x)
    val k = x2 % 1000000
    lookups(i + 1, x2, v1, v2, if mem(v1, k) then h1 + 1 else h1, if mem(v2, k) then h2 + 1 else h2)

pub fun main()
  val (x1, v1) = inserts(0, 42, Empty)
  val (x2, v2) = removes(1, x1, v1)
  val (h1, h2) = lookups(1, x2, v1, v2, 0, 0)
  val sum = fold(v2, 0, fn(_, v, s) s + v)
  println("size1 " ++ cardinal(v1).show ++ " size2 " ++ cardinal(v2).show ++ " hits1 " ++ h1.show ++ " hits2 " ++ h2.show ++ " sum " ++ sum.show)
