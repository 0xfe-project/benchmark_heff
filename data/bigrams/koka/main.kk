// bigrams: read input.txt, split it into lines (std split at "\n") and each
// line into words (split at " "); each word, and each pair of consecutive
// words on a line (a key w1 ++ " " ++ w2), counted in a hash table written
// here (std has none: a vector of chained buckets, FNV-1a over the key's
// code points, doubled when half full); the bigram keys sorted by a merge
// sort written here (std has no sort), byte order (std string <).
module main

import std/os/file
import std/os/path
import std/num/int64

type bucket
  BNil
  BCons(key : string, h : int64, count : int, rest : bucket)

val fnv-offset = 0xcbf29ce484222325.int64
val fnv-prime = 0x100000001b3.int64
val p = 1000000007

fun fnv(s : string) : int64
  var h := fnv-offset
  s.foreach fn(c)
    h := h.xor(c.int.int64) * fnv-prime
  h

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

// a hash table of counts: its buckets and how many keys it has (passed
// along uniquely, so its vector is assigned in place)
struct table
  buckets : vector<bucket>
  used : int

// the table with one more of w
fun add(t : table, w : string) : <div,exn> table
  match t
    Table(bs0, used) ->
      val cap0 = bs0.length
      var bs := if used * 2 >= cap0 then rehash(bs0, cap0 * 2) else bs0
      val h = fnv(w)
      val i = slot(h, bs.length)
      val b = bs[i]
      bs[i] := BNil
      val (b2, found) = bump(b, w, h)
      bs[i] := b2
      Table(bs, if found then used else used + 1)

fun pairs(t : table) : list<(string, int)>
  var all := []
  t.buckets.foreach fn(b)
    all := entries(b, all)
  all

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

// the keys "w1 w2" of each two consecutive words
fun adjacent(ws : list<string>) : list<string>
  match ws
    Cons(a, rest as Cons(b, _)) -> Cons(a ++ " " ++ b, adjacent(rest))
    _ -> Nil

// the most frequent key, the smallest of those tied
fun top(xs : list<(string, int)>) : (string, int)
  xs.foldl(("", 0)) fn(best, kv)
    if kv.snd > best.snd || (kv.snd == best.snd && kv.fst < best.fst) then kv else best

pub fun main()
  val text = read-text-file("input.txt".path)
  val empty = (Table(vector(4096, BNil), 0), Table(vector(4096, BNil), 0), 0, 0)
  val (counts1, counts2, words, bigrams) = text.split("\n").foldl(empty) fn(acc, line)
    if line.is-empty then acc
    else
      val ws = line.split(" ")
      val ks = adjacent(ws)
      match acc
        (c1, c2, n1, n2) -> (ws.foldl(c1, add), ks.foldl(c2, add), n1 + ws.length, n2 + ks.length)
  val pairs1 = counts1.pairs
  val pairs2 = counts2.pairs
  val sorted = merge-all(singletons(pairs2))
  var r := 0
  var check := 0
  sorted.foreach fn((_, c))
    r := r + 1
    check := (check + r * c) % p
  val (tw, tn) = top(pairs1)
  val (tb, tbn) = top(pairs2)
  println("words " ++ words.show)
  println("bigrams " ++ bigrams.show)
  println("distinct_words " ++ counts1.used.show)
  println("distinct_bigrams " ++ counts2.used.show)
  println("top_word " ++ tw ++ " " ++ tn.show)
  println("top_bigram " ++ tb ++ " " ++ tbn.show)
  println("check " ++ check.show)
