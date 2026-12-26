// graphemes: input.txt split into lines and words (std split), each word's
// chars (s.list) grouped into grapheme clusters by a recursive function
// with the restricted rule (std/text/unicode's graphemes joins combining
// marks only, not emoji sequences or flags); the clusters counted in a
// persistent AVL map keyed by the cluster's string (written here: Koka's
// std has no map); each word reversed by clusters (reverse, join), the
// lines of the reversed text joined and hashed char by char:
// h = (h * 31 + code point) mod 1000000007.
module main

import std/os/file
import std/os/path

val p = 1000000007

// ---- a persistent AVL map from strings to counts (std has no map) ----

type tmap
  Empty
  Node(l : tmap, k : string, v : int, r : tmap, h : int)

fun height(t : tmap) : int
  match t
    Empty -> 0
    Node(_, _, _, _, h) -> h

fun create(l : tmap, k : string, v : int, r : tmap) : tmap
  Node(l, k, v, r, max(height(l), height(r)) + 1)

fun bal(l : tmap, k : string, v : int, r : tmap) : tmap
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

// (the count of x raised by one)
fun bump(t : tmap, x : string) : tmap
  match t
    Empty -> Node(Empty, x, 1, Empty, 1)
    Node(l, k, v, r, h) ->
      val c = cmp(x, k)
      if c == Eq then Node(l, k, v + 1, r, h)
      elif c == Lt then bal(bump(l, x), k, v, r)
      else bal(l, k, v, bump(r, x))

fun fold(t : tmap, acc : a, f : (a, int) -> a) : a
  match t
    Empty -> acc
    Node(l, _, v, r, _) -> fold(r, f(fold(l, acc, f), v), f)

// ---- grapheme clusters, the restricted rule ----

fun extends(c : char) : bool
  val i = c.int
  (i >= 0x300 && i <= 0x36F) || i == 0xFE0F || i == 0x20E3 || (i >= 0x1F3FB && i <= 0x1F3FF) || i == 0x200D

fun regional(c : char) : bool
  c.int >= 0x1F1E6 && c.int <= 0x1F1FF

// (what extends a cluster begun, and what follows it)
fun cluster(cs : list<char>) : (list<char>, list<char>)
  match cs
    Cons(z, Cons(x, xs)) | z.int == 0x200D ->
      val (g, more) = cluster(xs)
      (Cons(z, Cons(x, g)), more)
    Cons(x, xs) | extends(x) ->
      val (g, more) = cluster(xs)
      (Cons(x, g), more)
    _ -> ([], cs)

// (a word's chars' grapheme clusters)
fun clusters(cs : list<char>) : div list<string>
  match cs
    Nil -> Nil
    Cons(c, Cons(r, rest)) | regional(c) && regional(r) ->
      val (g, more) = cluster(rest)
      Cons(Cons(c, Cons(r, g)).string, clusters(more))
    Cons(c, rest) ->
      val (g, more) = cluster(rest)
      Cons(Cons(c, g).string, clusters(more))

pub fun main()
  val text = read-text-file("input.txt".path)
  var lines := 0
  var words := 0
  var graphemes := 0
  var scalars := 0
  var counts := Empty
  var reversed := []
  text.split("\n").foreach fn(line)
    if line.is-notempty then
      lines := lines + 1
      val rev = line.split(" ").map fn(w)
        val cs = w.list
        val g = clusters(cs)
        words := words + 1
        graphemes := graphemes + g.length
        scalars := scalars + cs.length
        g.foreach fn(c) counts := bump(counts, c)
        g.reverse.join
      reversed := Cons(rev.join(" ") ++ "\n", reversed)
  var h := 0
  reversed.reverse.join.foreach fn(c)
    h := (h * 31 + c.int) % p
  println("lines " ++ lines.show)
  println("words " ++ words.show)
  println("graphemes " ++ graphemes.show)
  println("scalars " ++ scalars.show)
  println("distinct " ++ counts.fold(0, fn(n, _) n + 1).show)
  println("maxcount " ++ counts.fold(0, max).show)
  println("hash " ++ h.show)
