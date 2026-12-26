// sort: 1M ints, 300k strings ("s" and a number, by bytes) and 500k records
// (by key, then id descending), all drawn from one MINSTD stream
// (x = x * 48271 % 2147483647, from 42), each sorted; each sorted
// sequence's checksum: the sum of (rank + 1) * value mod 1e9+7 (a
// string's value its number, a record's its id).  Koka's std has no sort:
// a stable bottom-up merge sort of lists written here (merging pairs of
// runs, as GHC's Data.List.sort does).
module main

struct record
  key : int
  rid : int

val m = 1000000007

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

// each element a run of its own (not std map: Koka 3.2.2 compiles its
// specialisation without the tail call, too deep for 1M elements)
fun singletons(xs : list<a>) : list<list<a>>
  match xs
    Nil -> Nil
    Cons(x, xx) -> Cons([x], singletons(xx))

fun sort(xs : list<a>, lt : (a, a) -> bool) : div list<a>
  merge-all(singletons(xs), lt)

fun check(xs : list<a>, f : a -> int) : int
  fun go(ys, i : int, c : int) : int
    match ys
      Nil -> c
      Cons(y, yy) -> go(yy, i + 1, (c + (i + 1) * f(y)) % m)
  go(xs, 0, 0)

// the next k values of the stream from x, f(index, value) each, in order
fun draw(i : int, k : int, x : int, f : (int, int) -> a, acc : list<a>) : div (int, list<a>)
  if i == k then (x, acc.reverse)
  else
    val x2 = (x * 48271) % 2147483647
    draw(i + 1, k, x2, f, Cons(f(i, x2), acc))

pub fun main()
  val (x1, ints) = draw(0, 1000000, 42, fn(_, v) v, [])
  val (x2, strs) = draw(0, 300000, x1, fn(_, v) "s" ++ v.show, [])
  val (_, recs) = draw(0, 500000, x2, fn(i, v) Record(v % 1000, i), [])
  val si = sort(ints, fn(a, b) a < b)
  val ss = sort(strs, fn(a, b) a < b)
  val sr = sort(recs, fn(a : record, b : record) if a.key != b.key then a.key < b.key else b.rid < a.rid)
  println("ints " ++ check(si, fn(v) v).show)
  println("strings " ++ check(ss, fn(s) s.slice.drop(1).string.parse-int.default(0)).show)
  println("records " ++ check(sr, fn(r : record) r.rid).show)
