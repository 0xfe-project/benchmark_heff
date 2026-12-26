// edit_distance: the Levenshtein distance of two strings of L letters of
// "acgt" (each letter x % 4 of a MINSTD stream, x = x * 48271 % 2147483647,
// from 1 and from 2), by the dynamic programming table kept as two rows.
module main

val l = 15000

fun letters(x0 : int) : vector<char>
  var x := x0
  vector-init(l) fn(_)
    x := x * 48271 % 2147483647
    match x % 4
      0 -> 'a'
      1 -> 'c'
      2 -> 'g'
      _ -> 't'

fun distance(s : vector<char>, t : vector<char>) : exn int
  var prev := vector-init(l + 1, fn(j) j)
  var cur := vector(l + 1, 0)
  for(1, l) fn(i)
    val si = s[i - 1]
    cur[0] := i
    for(1, l) fn(j)
      val d = prev[j - 1] + (if si != t[j - 1] then 1 else 0)
      val up = prev[j] + 1
      val left = cur[j - 1] + 1
      cur[j] := min(d, min(up, left))
    val tmp = prev
    prev := cur
    cur := tmp
  prev[l]

pub fun main()
  println("distance " ++ distance(letters(1), letters(2)).show)
