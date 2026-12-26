// numfmt: 1M integers and 1M floats formatted into one text, each on a
// line: the integers x - 1073741823 (int show), the floats
// ((x % 2000001) - 1000000) / 64 with six decimals (std show-fixed(6);
// each exact in binary and in six decimals, so no rounding is asked of
// the formatter), x drawn from MINSTD (x = x * 48271 % 2147483647, from
// 42), an integer and then a float each step; the lines consed into a list
// and joined once (Koka has no string builder); prints the text's length
// and byte sum.
module main

import std/num/float64

val n = 1000000

fun lines(i : int, x : int, acc : list<string>) : div list<string>
  if i == n then acc
  else
    val x1 = (x * 48271) % 2147483647
    val a = (x1 - 1073741823).show ++ "\n"
    val x2 = (x1 * 48271) % 2147483647
    val f = ((x2 % 2000001) - 1000000).float64 / 64.0
    val b = f.show-fixed(6) ++ "\n"
    lines(i + 1, x2, Cons(b, Cons(a, acc)))

pub fun main()
  val s = lines(0, 42, []).reverse-join
  var len := 0
  var sum := 0
  s.foreach fn(c)
    len := len + 1
    sum := sum + c.int
  println("numbers " ++ (2 * n).show ++ " bytes " ++ len.show ++ " sum " ++ sum.show)
