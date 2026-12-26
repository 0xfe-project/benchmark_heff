// pidigits: the benchmarks game's pidigits, 5000 digits of pi by the
// unbounded spigot (Gibbons) on Koka's own arbitrary-precision int; ten
// digits a line, then a tab, ':' and how many so far.
module main

val n = 5000

fun spigot(k : int, i : int, acc : int, den : int, num : int, line : string) : <console,div> ()
  if i < n then
    val k1 = k + 1
    val k2 = k1 * 2 + 1
    val acc1 = (acc + num * 2) * k2
    val den1 = den * k2
    val num1 = num * k1
    if num1 > acc1 then spigot(k1, i, acc1, den1, num1, line)
    else
      val (d, r) = divmod(num1 * 3 + acc1, den1)
      if r + num1 >= den1 then spigot(k1, i, acc1, den1, num1, line)
      else
        val line1 = line ++ d.show
        val i1 = i + 1
        val line2 = if i1 % 10 == 0 || i1 == n then
                      println(line1.pad-right(10) ++ "\t:" ++ i1.show)
                      ""
                    else line1
        spigot(k1, i1, (acc1 - den1 * d) * 10, den1, num1 * 10, line2)

pub fun main()
  spigot(0, 0, 0, 1, 1, "")
