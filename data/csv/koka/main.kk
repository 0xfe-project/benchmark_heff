// csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
// may be quoted, "" a quote inside) parsed by a hand-written RFC 4180 state
// machine (std has no CSV) over std string foreach, unquoted fields copied
// out by their byte offsets, quoted ones gathered a char at a time; per
// city (a persistent AVL map written here: std has no map): rows, the sum
// of the amounts (in cents), the sum of the quantities and the largest
// amount; the cities in byte order.
module main

import std/os/file
import std/os/path

struct city
  rows : int
  cents : int
  qty : int
  most : int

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

// the digits of s as a number ('.' skipped)
fun number(s : string) : int
  var v := 0
  s.foreach fn(c)
    if c != '.' then v := v * 10 + (c.int - 48)
  v

// the UTF-8 width of a char
fun width(c : char) : int
  val cp = c.int
  if cp < 0x80 then 1 elif cp < 0x800 then 2 elif cp < 0x10000 then 3 else 4

fun parse(s : string) : <div,exn> (int, tmap<city>)
  var cities := Empty
  var nrows := 0
  var fields := []          // the fields of the row so far, last first
  var state := -1           // -1 header, 0 field start, 1 unquoted, 2 quoted, 3 quote in quoted
  var start := 0
  var pos := 0
  var quoted := []          // the chars of a quoted field so far, last first
  fun end-row() : <local<_h>,exn,div> ()
    match fields.reverse
      Cons(_, Cons(_, Cons(name, Cons(amount, Cons(q, _))))) ->
        val ncents = number(amount)
        val nqty = number(q)
        val c = match find(cities, name)
                  Just(c) -> City(c.rows + 1, c.cents + ncents, c.qty + nqty, max(c.most, ncents))
                  Nothing -> City(1, ncents, nqty, ncents)
        cities := add(cities, name, c)
      _ -> ()
    nrows := nrows + 1
    fields := []
  s.foreach fn(c)
    if state == -1 then
      if c == '\n' then state := 0
    elif state == 0 then
      if c == '"' then
        state := 2
        quoted := []
      elif c == ',' then fields := Cons("", fields)
      elif c == '\n' then
        fields := Cons("", fields)
        end-row()
      else
        state := 1
        start := pos
    elif state == 1 then
      if c == ',' || c == '\n' then
        fields := Cons(@new-sslice(s, start, pos - start).string, fields)
        state := 0
        if c == '\n' then end-row()
    elif state == 2 then
      if c == '"' then state := 3 else quoted := Cons(c, quoted)
    else
      if c == '"' then
        quoted := Cons('"', quoted)
        state := 2
      elif c == ',' || c == '\n' then
        fields := Cons(quoted.reverse.string, fields)
        state := 0
        if c == '\n' then end-row()
    pos := pos + width(c)
  // a last row without its line feed
  if state == 1 then fields := Cons(@new-sslice(s, start, pos - start).string, fields)
  elif state == 3 then fields := Cons(quoted.reverse.string, fields)
  if state > 0 || fields.is-cons then end-row()
  (nrows, cities)

pub fun main()
  val s = read-text-file("input.csv".path)
  val (nrows, cities) = parse(s)
  println("rows " ++ nrows.show)
  fold(cities, [], fn(k, c, acc) Cons((k, c), acc)).reverse.foreach fn((k, c))
    println(k ++ " " ++ c.rows.show ++ " " ++ c.cents.show ++ " " ++ c.qty.show ++ " " ++ c.most.show)
