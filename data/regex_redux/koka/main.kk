// regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
// headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
// matches counted, then the five IUB substitutions made one after another;
// prints the counts and the three lengths.  std/text/regex (PCRE2, which
// ships with Koka).  Each pcre2_match call (one a match) re-validates the
// UTF-8 of the rest of the subject, so the many-match steps are quadratic.
module main

import std/os/file
import std/os/path
import std/text/regex

val variants = ["agggtaaa|tttaccct", "[cgt]gggtaaa|tttaccc[acg]", "a[act]ggtaaa|tttacc[agt]t",
                "ag[act]gtaaa|tttac[agt]ct", "agg[act]taaa|ttta[agt]cct", "aggg[acg]aaa|ttt[cgt]ccct",
                "agggt[cgt]aa|tt[acg]accct", "agggta[cgt]a|t[acg]taccct", "agggtaa[cgt]|[acg]ttaccct"]

val subst = [("tHa[Nt]", "<4>"), ("aND|caN|Ha[DS]|WaS", "<3>"), ("a[NSt]|BY", "<2>"), ("<[^>]*>", "|"),
             ("\\|[^|][^|]*\\|", "-")]

pub fun main()
  val text = read-text-file("input.txt".path)
  val sq = text.replace-all(regex(">[^\n]*\n|\n"), "")
  variants.foreach fn(v)
    // exec-all gives the parts between the matches and the matches, alternating
    val parts = regex(v).exec-all(sq).length
    println(v ++ " " ++ ((parts - 1) / 2).show)
  val s = subst.foldl(sq, fn(acc, (p, r)) acc.replace-all(regex(p), r))
  println("")
  println(text.count.show)
  println(sq.count.show)
  println(s.count.show)
