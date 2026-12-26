// str_words: read the 96 MiB UTF-8 input.txt, split it into words at ' '
// and '\n' (one scan with std string foreach; each word copied out of the
// text as a string by its byte offsets), count each word in a hash table
// written here (std has none: a vector of buckets, chained, FNV-1a over the
// word's code points, doubled when half full), then: words, distinct words,
// the highest count, and the sum over the distinct words in byte order
// (a merge sort written here) of (rank+1)*count mod 1e9+7.
module main

import std/os/file
import std/os/path
import std/num/int64

type bucket
  BNil
  BCons(key : string, h : int64, count : int, rest : bucket)

val fnv-offset = 0xcbf29ce484222325.int64
val fnv-prime = 0x100000001b3.int64

// the count of w raised by one in bucket b, and whether w was there
fun bump(b : bucket, w : string, h : int64) : (bucket, bool)
  match b
    BNil -> (BCons(w, h, 1, BNil), False)
    BCons(k, kh, c, rest) ->
      if kh == h && k == w then (BCons(k, kh, c + 1, rest), True)
      else
        val (rest2, found) = bump(rest, w, h)
        (BCons(k, kh, c, rest2), found)

fun slot(h : int64, cap : int) : int
  h.and((cap - 1).int64).int

fun rehash(old : vector<bucket>, cap : int) : <div,exn> vector<bucket>
  var nb := vector(cap, BNil)
  fun move(b : bucket) : <local<_h>,exn,div> ()
    match b
      BNil -> ()
      BCons(k, h, c, rest) ->
        val i = slot(h, cap)
        nb[i] := BCons(k, h, c, nb[i])
        move(rest)
  old.foreach(move)
  nb

fun entries(b : bucket, acc : list<(string, int)>) : list<(string, int)>
  match b
    BNil -> acc
    BCons(k, _, c, rest) -> entries(rest, Cons((k, c), acc))

// a stable bottom-up merge sort of lists by key
fun merge(xs : list<(string, int)>, ys : list<(string, int)>) : list<(string, int)>
  match xs
    Nil -> ys
    Cons(x, xx) -> match ys
      Nil -> xs
      Cons(y, yy) -> if y.fst < x.fst then Cons(y, merge(xs, yy)) else Cons(x, merge(xx, ys))

fun merge-pairs(xss : list<list<(string, int)>>) : list<list<(string, int)>>
  match xss
    Cons(a, Cons(b, rest)) -> Cons(merge(a, b), merge-pairs(rest))
    _ -> xss

fun merge-all(xss : list<list<(string, int)>>) : div list<(string, int)>
  match xss
    Nil -> Nil
    Cons(x, Nil) -> x
    _ -> merge-all(merge-pairs(xss))

fun singletons(xs : list<a>) : list<list<a>>
  match xs
    Nil -> Nil
    Cons(x, xx) -> Cons([x], singletons(xx))

// the UTF-8 width of a char
fun width(c : char) : int
  val cp = c.int
  if cp < 0x80 then 1 elif cp < 0x800 then 2 elif cp < 0x10000 then 3 else 4

fun count-words(s : string) : <div,exn> (int, list<(string, int)>)
  var cap := 65536
  var buckets := vector(cap, BNil)
  var used := 0
  var words := 0
  fun add(w : string, h : int64) : <local<_h>,exn,div> ()
    if used * 2 >= cap then
      cap := cap * 2
      buckets := rehash(buckets, cap)
    val i = slot(h, cap)
    val b = buckets[i]
    buckets[i] := BNil
    val (b2, found) = bump(b, w, h)
    buckets[i] := b2
    if !found then used := used + 1
    words := words + 1
  var start := 0
  var pos := 0
  var h := fnv-offset
  s.foreach fn(c)
    if c == ' ' || c == '\n' then
      if start < pos then add(@new-sslice(s, start, pos - start).string, h)
      start := pos + 1
      h := fnv-offset
    else
      h := h.xor(c.int.int64) * fnv-prime
    pos := pos + width(c)
  if start < pos then add(@new-sslice(s, start, pos - start).string, h)
  var all := []
  buckets.foreach fn(b)
    all := entries(b, all)
  (words, all)

pub fun main()
  val s = read-text-file("input.txt".path)
  val (words, all) = count-words(s)
  val sorted = merge-all(singletons(all))
  var j := 0
  var best := 0
  var sum := 0
  sorted.foreach fn((_, c))
    j := j + 1
    best := max(best, c)
    sum := (sum + j * c) % 1000000007
  println("words " ++ words.show)
  println("distinct " ++ j.show)
  println("max " ++ best.show)
  println("check " ++ sum.show)
