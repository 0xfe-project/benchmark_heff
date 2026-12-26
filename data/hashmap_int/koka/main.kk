// hashmap_int: Koka's standard library has no hash map (std/data/map,
// dict and imap are empty stubs), so an open-addressing table written over
// two vectors held in local variables, assigned in place (`v[i] := x`,
// the vector being unique): linear probing, tombstones, doubled when more
// than 3/4 used, as C's.
import std/num/int64

val n = 4000000
val empty-key = -1
val tomb = -2

// the slot a key's hash leads to (Fibonacci hashing, as C's)
fun home( k : int, lowbits : int ) : int
  (k.int64 * -7046029254386353131.int64).shr(20).and(lowbits.int64).int

fun next-slot( i : int, lowbits : int ) : int
  (i + 1).int64.and(lowbits.int64).int

// where k is, or -1
fun find( ^keys : vector<int>, k : int ) : <div,exn> int
  val lowbits = keys.length - 1
  fun probe( i : int )
    val q = keys[i]
    if q == k then i
    elif q == empty-key then -1
    else probe(next-slot(i, lowbits))
  probe(home(k, lowbits))

// where k goes: (its slot, 0) where it is bound; else (the first
// tombstone on its way, 1), or (the empty slot that ends it, 2)
fun slot-for( ^keys : vector<int>, k : int ) : <div,exn> (int,int)
  val lowbits = keys.length - 1
  fun probe( i : int, t : int )
    val q = keys[i]
    if q == k then (i, 0)
    elif q == empty-key then (if t >= 0 then (t, 1) else (i, 2))
    else probe(next-slot(i, lowbits), if q == tomb && t < 0 then i else t)
  probe(home(k, lowbits), -1)

// the bound keys and their values in a table of twice the slots
fun grown( ok : vector<int>, ov : vector<int> ) : <div,exn> (vector<int>,vector<int>)
  val cap = ok.length * 2
  var keys := vector(cap, empty-key)
  var vals := vector(cap, 0)
  for(0, ok.length - 1) fn(j)
    val q = ok[j]
    if q >= 0 then
      val (s, _) = slot-for(keys, q)
      keys[s] := q
      vals[s] := ov[j]
  (keys, vals)

fun bench() : <div,exn> (int,int,int,int,int)
  var keys := vector(16, empty-key)
  var vals := vector(16, 0)
  var size := 0
  var used := 0
  var x := 42
  for(0, n - 1) fn(i)
    x := x * 48271 % 2147483647
    val k = x % (2 * n)
    val (s, kind) = slot-for(keys, k)
    keys[s] := k
    vals[s] := i
    if kind > 0 then size := size + 1
    if kind == 2 then
      used := used + 1
      if used * 4 > keys.length * 3 then
        val (nk, nv) = grown(keys, vals)
        keys := nk
        vals := nv
        used := size
  val size1 = size
  var hits := 0
  var sum := 0
  for(0, n - 1) fn(_)
    x := x * 48271 % 2147483647
    val s = find(keys, x % (2 * n))
    if s >= 0 then
      hits := hits + 1
      sum := sum + vals[s]
  var deleted := 0
  for(0, n / 2 - 1) fn(_)
    x := x * 48271 % 2147483647
    val s = find(keys, x % (2 * n))
    if s >= 0 then
      keys[s] := tomb
      size := size - 1
      deleted := deleted + 1
  (size1, hits, sum, deleted, size)

pub fun main()
  val (size1, hits, sum, deleted, left) = bench()
  println("size " ++ size1.show)
  println("hits " ++ hits.show)
  println("sum " ++ sum.show)
  println("deleted " ++ deleted.show)
  println("left " ++ left.show)
