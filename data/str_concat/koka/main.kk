// str_concat: decimal((i*7919) % 1000003) and ',' for i < 10M made into one
// string s (Koka has no string builder and `++` copies: the pieces are
// consed into a list and joined once, std reverse-join); s cut at commas
// (std split) into its 10M fields, hashed over and kept in a list last
// first; joined reversed with ';' (std join); every 1000th byte of the
// result sampled.
module main

val n = 10000000

fun pieces(i : int, acc : list<string>) : div list<string>
  if i == n then acc else pieces(i + 1, Cons(((i * 7919) % 1000003).show ++ ",", acc))

// the hash over the fields and the fields last first
fun fields(fs : list<string>, h : int, acc : list<string>, k : int) : (int, list<string>, int)
  match fs
    Nil -> (h, acc, k)
    Cons(f, Nil) | f.is-empty -> (h, acc, k)   // after the last comma
    Cons(f, rest) ->
      val c0 = match f.head-char
                 Just(c) -> c.int
                 Nothing -> 0
      fields(rest, (h * 31 + f.count + c0) % 1000000007, Cons(f, acc), k + 1)

// the byte (an ASCII char) of t at byte offset i
fun byte-at(t : string, i : int) : int
  match @new-sslice(t, i, 1).next
    Just((c, _)) -> c.int
    Nothing -> 0

pub fun main()
  val s = pieces(0, []).reverse-join
  val len-s = s.count
  val (h, fs, k) = fields(s.split(","), 0, [], 0)
  val t = fs.join(";")
  val len-t = t.count
  var sample := 0
  var i := 0
  while { i < len-t }
    sample := sample + byte-at(t, i)
    i := i + 1000
  println("len_s " ++ len-s.show)
  println("fields " ++ k.show)
  println("hash " ++ h.show)
  println("len_t " ++ len-t.show)
  println("sample " ++ sample.show)
