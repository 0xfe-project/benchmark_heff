// knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
// the >THREE sequence (upper-cased) and its k-mers counted for
// k = 1, 2, 3, 4, 6, 12, 18; prints the 1-mers and 2-mers by count (then
// by name) and the counts of five sequences (counts, not the game's
// percentages).  Koka's std has no hash map: a hash table written here (a
// vector of chained buckets, FNV-1a, doubled at half full) keyed by slices
// of the sequence (each k-mer its offset into a vector of the sequence's
// chars, compared char by char), as rust's HashMap<&[u8]> is.
module main

import std/os/file
import std/os/path
import std/num/int64

type bucket
  BNil
  BCons(off : int, h : int64, count : int, rest : bucket)

val fnv-offset = 0xcbf29ce484222325.int64
val fnv-prime = 0x100000001b3.int64

fun slot(h : int64, cap : int) : int
  h.and((cap - 1).int64).int

// FNV-1a over the k chars of v from offset i
fun hash(v : vector<char>, i : int, k : int) : <div,exn> int64
  fun go(j : int, h : int64) : <div,exn> int64
    if j == k then h else go(j + 1, h.xor(v[i + j].int.int64) * fnv-prime)
  go(0, fnv-offset)

// do the k chars of a at i equal those of b at j?
fun same(a : vector<char>, i : int, b : vector<char>, j : int, k : int) : <div,exn> bool
  if k == 0 then True
  elif a[i] != b[j] then False
  else same(a, i + 1, b, j + 1, k - 1)

// the count of the k-mer at i raised by one in b, and whether it was there
fun bump(seq : vector<char>, b : bucket, i : int, h : int64, k : int) : <div,exn> (bucket, bool)
  match b
    BNil -> (BCons(i, h, 1, BNil), False)
    BCons(o, oh, c, rest) ->
      if oh == h && same(seq, o, seq, i, k) then (BCons(o, oh, c + 1, rest), True)
      else
        val (rest2, found) = bump(seq, rest, i, h, k)
        (BCons(o, oh, c, rest2), found)

fun rehash(old : vector<bucket>, cap : int) : <div,exn> vector<bucket>
  var nb := vector(cap, BNil)
  fun move(b : bucket) : <local<_h>,exn,div> ()
    match b
      BNil -> ()
      BCons(o, h, c, rest) ->
        val i = slot(h, cap)
        nb[i] := BCons(o, h, c, nb[i])
        move(rest)
  old.foreach(move)
  nb

// the table of the k-mers of seq and their counts
fun count(seq : vector<char>, k : int) : <div,exn> vector<bucket>
  var cap := 1024
  var buckets := vector(cap, BNil)
  var used := 0
  for(0, seq.length - k) fn(i)
    if used * 2 >= cap then
      cap := cap * 2
      buckets := rehash(buckets, cap)
    val h = hash(seq, i, k)
    val j = slot(h, cap)
    val b = buckets[j]
    buckets[j] := BNil
    val (b2, found) = bump(seq, b, i, h, k)
    buckets[j] := b2
    if !found then used := used + 1
  buckets

// the count of the k-mer key (as a vector of chars) in table t
fun lookup(t : vector<bucket>, seq : vector<char>, key : vector<char>) : <div,exn> int
  val k = key.length
  val h = hash(key, 0, k)
  fun go(b : bucket) : <div,exn> int
    match b
      BNil -> 0
      BCons(o, oh, c, rest) -> if oh == h && same(seq, o, key, 0, k) then c else go(rest)
  go(t[slot(h, t.length)])

// a stable merge sort of lists (pairs of runs merged)
fun merge(xs : list<a>, ys : list<a>, lt : (a, a) -> bool) : list<a>
  match xs
    Nil -> ys
    Cons(x, xx) -> match ys
      Nil -> xs
      Cons(y, yy) -> if lt(y, x) then Cons(y, merge(xs, yy, lt)) else Cons(x, merge(xx, ys, lt))

fun merge-pairs(xss : list<list<a>>, lt : (a, a) -> bool) : list<list<a>>
  match xss
    Cons(a, Cons(b, rest)) -> Cons(merge(a, b, lt), merge-pairs(rest, lt))
    _ -> xss

fun merge-all(xss : list<list<a>>, lt : (a, a) -> bool) : div list<a>
  match xss
    Nil -> Nil
    Cons(x, Nil) -> x
    _ -> merge-all(merge-pairs(xss, lt), lt)

fun sort(xs : list<a>, lt : (a, a) -> bool) : div list<a>
  merge-all(xs.map(fn(x) [x]), lt)

// the (k-mer, count) pairs of table t
fun pairs(t : vector<bucket>, seq : vector<char>, k : int) : <div,exn> list<(string, int)>
  var acc := []
  fun go(b : bucket) : <local<_h>,div,exn> ()
    match b
      BNil -> ()
      BCons(o, _, c, rest) ->
        acc := Cons((list(o, o + k - 1).map(fn(j) seq[j]).string, c), acc)
        go(rest)
  t.foreach(go)
  acc

pub fun main()
  val text = read-text-file("input.txt".path)
  val lines = text.split("\n").drop-while(fn(l) !l.starts-with(">THREE").bool)
  val seqlines = lines.drop(1).take-while(fn(l) !l.starts-with(">").bool)
  val seq = seqlines.join.to-upper.vector
  for(1, 2) fn(k)
    val ps = pairs(count(seq, k), seq, k)
    val sorted = sort(ps, fn((a, x), (b, y)) if x != y then x > y else a < b)
    sorted.foreach fn((name, c))
      println(name ++ " " ++ c.show)
    println("")
  ["GGT", "GGTA", "GGTATT", "GGTATTTTAATT", "GGTATTTTAATTTATAGT"].foreach fn(s)
    val key = s.vector
    val c = lookup(count(seq, key.length), seq, key)
    println(c.show ++ "\t" ++ s)
