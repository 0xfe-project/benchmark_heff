// fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
// ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
// against cumulative probabilities, lines of 60), then its
// reverse-complement (each record's sequence reversed and complemented,
// lines of 60); prints each text's length and Adler-32 (written here: std
// has none).  Koka has no byte strings or string builder: each line is
// made as a list of chars turned into a string, the lines joined once;
// the sequence read back through a vector of its chars.
module main

import std/num/float64

val n = 1000000

val alu = "GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA"

val iub = [('a', 0.27), ('c', 0.12), ('g', 0.12), ('t', 0.27), ('B', 0.02), ('D', 0.02), ('H', 0.02), ('K', 0.02),
           ('M', 0.02), ('N', 0.02), ('R', 0.02), ('S', 0.02), ('V', 0.02), ('W', 0.02), ('Y', 0.02)]

val homo = [('a', 0.3029549426680), ('c', 0.1979883004921), ('g', 0.1975473066391), ('t', 0.3015094502008)]

// the lines (last first) of `count` chars of src repeated, prepended to acc
fun repeat(src : vector<char>, count : int, acc : list<string>) : <div,exn> list<string>
  val len = src.length
  fun go(i : int, acc1 : list<string>) : <div,exn> list<string>
    if i >= count then acc1
    else
      val k = min(60, count - i)
      val line = list(i, i + k - 1).map(fn(j) src[j % len]).string
      go(i + k, Cons(line, acc1))
  go(0, acc)

// running sums of the probabilities
fun cumulative(qs : list<float64>, p : float64) : list<float64>
  match qs
    Nil -> Nil
    Cons(q, rest) -> Cons(p + q, cumulative(rest, p + q))

// the char drawn for r: the first whose cumulative probability exceeds r
fun pick(chars : vector<char>, cum : vector<float64>, r : float64, j : int) : <div,exn> char
  if j < chars.length - 1 && !(r < cum[j]) then pick(chars, cum, r, j + 1) else chars[j]

// k chars drawn by the LCG from seed (consed onto line, last first); the seed after
fun draw(chars : vector<char>, cum : vector<float64>, k : int, seed : int, line : list<char>) : <div,exn> (list<char>, int)
  if k == 0 then (line, seed)
  else
    val last = (seed * 3877 + 29573) % 139968
    draw(chars, cum, k - 1, last, Cons(pick(chars, cum, last.float64 / 139968.0, 0), line))

// the lines (last first) of `count` chars drawn from table, prepended to acc; the seed after
fun randomly(table : list<(char, float64)>, count : int, seed : int, acc : list<string>) : <div,exn> (list<string>, int)
  val chars = table.map(fst).vector
  val cum = cumulative(table.map(snd), 0.0).vector
  fun go(i : int, s0 : int, acc1 : list<string>) : <div,exn> (list<string>, int)
    if i >= count then (acc1, s0)
    else
      val k = min(60, count - i)
      val (line, s1) = draw(chars, cum, k, s0, [])
      go(i + k, s1, Cons(line.reverse.string, acc1))
  go(0, seed, acc)

fun adler32(s : string) : int
  var a := 1
  var b := 0
  s.foreach fn(c)
    a := (a + c.int) % 65521
    b := (b + a) % 65521
  b * 65536 + a

// complement table indexed by char code
val comp : vector<char> =
  val from = "ACBDGHKMNSRUTWVYacbdghkmnsrutwvy".list
  val to = "TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR".list
  vector-init-total(128) fn(i)
    match zip(from, to).filter(fn((f, _)) f.int == i)
      Cons((_, t), _) -> t
      Nil -> i.char

// the reverse-complement lines of seq (chars), 60 a line, prepended to acc
fun revlines(seq : vector<char>, acc : list<string>) : <div,exn> list<string>
  fun line(k : int, m : int, cs : list<char>) : <div,exn> list<char>
    // chars k-1 down to k-m, complemented
    if m == 0 then cs.reverse
    else line(k - 1, m - 1, Cons(comp[seq[k - 1].int], cs))
  fun go(k : int, acc1 : list<string>) : <div,exn> list<string>
    if k <= 0 then acc1
    else
      val m = min(60, k)
      go(k - m, Cons(line(k, m, []).string, acc1))
  go(seq.length, acc)

fun revcomp(f : string) : <div,exn> string
  // records: a header line, then sequence lines up to the next '>'
  fun records(ls : list<string>, acc : list<string>) : <div,exn> list<string>
    match ls
      Nil -> acc
      Cons(header, rest) ->
        val seqlines = rest.take-while(fn(l) !l.starts-with(">").bool)
        val others = rest.drop-while(fn(l) !l.starts-with(">").bool)
        val seq = seqlines.join.vector
        records(others, revlines(seq, Cons(header, acc)))
  val ls = f.split("\n").filter(is-notempty)
  records(ls, []).reverse.join-end("\n")

pub fun main()
  val ls1 = repeat(alu.vector, 2 * n, [">ONE Homo sapiens alu"])
  val (ls2, seed) = randomly(iub, 3 * n, 42, Cons(">TWO IUB ambiguity codes", ls1))
  val (ls3, _) = randomly(homo, 5 * n, seed, Cons(">THREE Homo sapiens frequency", ls2))
  val f = ls3.reverse.join-end("\n")
  val r = revcomp(f)
  println("fasta " ++ f.count.show ++ " " ++ adler32(f).show)
  println("revcomp " ++ r.count.show ++ " " ++ adler32(r).show)
