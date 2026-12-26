// str_runes: read the 32 MiB UTF-8 input.txt into a string and walk it
// rune by rune 8 times (std string foreach, decoding each UTF-8 sequence
// into a char): runes, non-ASCII runes, sum of non-ASCII code points.
module main

import std/os/file
import std/os/path

val passes = 8

pub fun main()
  val s = read-text-file("input.txt".path)
  var n := 0
  var k := 0
  var sum := 0
  for(1, passes) fn(_)
    s.foreach fn(c)
      n := n + 1
      val cp = c.int
      if cp >= 128 then
        k := k + 1
        sum := sum + cp
  println("runes " ++ n.show)
  println("nonascii " ++ k.show)
  println("cpsum " ++ sum.show)
