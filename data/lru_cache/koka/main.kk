// lru_cache: an LRU cache of C entries from Int keys to a use count,
// driven by N accesses whose keys come from MINSTD (x = x * 48271 %
// 2147483647, from 7): r % 4 == 0 picks (r / 4) % 1000000, else
// (r / 4) % 100000.  A hit bumps the count and makes the entry the most
// recently used; a miss evicts the least recently used one when full
// (evsum += key * count) and inserts the key with count 1.  At the end
// check = sum over the entries, most recently used first, of
// (rank + 1) * (key + count), mod P.
// Koka's std has no map (std/data/map, dict and imap are empty stubs), so
// the Haskell way over a persistent AVL written here (OCaml Map's
// algorithm, as map_int's): key -> (stamp, count) and stamp -> key,
// stamps from a global counter, so the smallest stamp is the least
// recently used.  The maps are passed along uniquely, so Perceus updates
// them in place.
module main

val capacity = 200000
val n = 10000000
val p = 1000000007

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

// (right to left: the largest key first)
fun fold-desc(t : tmap<v>, acc : a, f : (int, v, a) -> a) : a
  match t
    Empty -> acc
    Node(l, k, v, r, _) -> fold-desc(l, f(k, v, fold-desc(r, acc, f)), f)

// ---- the cache ----

value struct entry
  stamp : int
  count : int

struct lru
  entries : tmap<entry>  // key -> (stamp, count)
  order : tmap<int>      // stamp -> key
  size : int
  stamp : int
  hits : int
  misses : int
  evictions : int
  evsum : int

// (the least recently used entry dropped: its key and count)
fun evict(entries : tmap<entry>, order : tmap<int>) : (tmap<entry>, tmap<int>, int, int)
  val (_, k) = min-binding(order, 0, 0)
  val cnt = match find(entries, k)
    Just(e) -> e.count
    Nothing -> 0
  (remove(entries, k), remove-min(order), k, cnt)

fun access(c : lru, key : int) : lru
  match c
    Lru(entries, order, size, now, hits, misses, evictions, evsum) ->
      match find(entries, key)
        Just(e) ->
          Lru(add(entries, key, Entry(now, e.count + 1)), add(remove(order, e.stamp), now, key),
              size, now + 1, hits + 1, misses, evictions, evsum)
        Nothing ->
          if size == capacity then
            val (entries1, order1, k, cnt) = evict(entries, order)
            Lru(add(entries1, key, Entry(now, 1)), add(order1, now, key),
                size, now + 1, hits, misses + 1, evictions + 1, (evsum + k * cnt) % p)
          else
            Lru(add(entries, key, Entry(now, 1)), add(order, now, key),
                size + 1, now + 1, hits, misses + 1, evictions, evsum)

fun key-of(r : int) : int
  if r % 4 == 0 then (r / 4) % 1000000 else (r / 4) % 100000

fun accesses(i : int, x : int, c : lru) : div lru
  if i == n then c
  else
    val x2 = (x * 48271) % 2147483647
    accesses(i + 1, x2, access(c, key-of(x2)))

pub fun main()
  val c = accesses(0, 7, Lru(Empty, Empty, 0, 0, 0, 0, 0, 0))
  val entries = c.entries
  // (descending stamps: the most recently used first)
  val (_, check) = fold-desc(c.order, (1, 0)) fn(_, k, acc)
    val (rank, sum) = acc
    val cnt = match find(entries, k)
      Just(e) -> e.count
      Nothing -> 0
    (rank + 1, (sum + rank * (k + cnt)) % p)
  println("hits " ++ c.hits.show)
  println("misses " ++ c.misses.show)
  println("evictions " ++ c.evictions.show)
  println("evsum " ++ c.evsum.show)
  println("check " ++ check.show)
