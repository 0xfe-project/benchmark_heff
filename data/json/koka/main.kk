// json: input.json parsed into a tree (a hand-written recursive-descent
// parser over string slices: Koka's std has no JSON), the tree walked (how
// many objects, arrays, numbers and their sum, strings and their bytes,
// booleans and nulls), then written back as minified JSON (the pieces
// consed into a list and joined once: Koka has no string builder), whose
// length is printed.
module main

import std/os/file
import std/os/path
import std/num/float64

type json
  JNull
  JBool(b : bool)
  JInt(n : int)
  JFloat(f : float64)
  JStr(s : string)
  JArr(items : list<json>)
  JObj(fields : list<(string, json)>)

fun is-ws(c : char) : bool
  c == ' ' || c == '\n' || c == '\t' || c == '\r'

fun ws(s : sslice) : div sslice
  match s.next
    Just((c, rest)) | is-ws(c) -> ws(rest)
    _ -> s

fun expect(s : sslice, c : char) : exn sslice
  match s.next
    Just((d, rest)) | d == c -> rest
    _ -> throw("expected " ++ c.string)

// n hex digits as a number
fun hex(s : sslice, n : int, v : int) : <exn,div> (int, sslice)
  if n == 0 then (v, s)
  else match s.next
    Just((c, rest)) ->
      val d = if c.is-digit then c.int - 48
              elif c >= 'a' && c <= 'f' then c.int - 87
              elif c >= 'A' && c <= 'F' then c.int - 55
              else throw("bad \\u escape")
      hex(rest, n - 1, v * 16 + d)
    Nothing -> throw("bad \\u escape")

// the rest of a string after its opening quote (chars gathered last first)
fun str(s : sslice, acc : list<char>) : <exn,div> (string, sslice)
  match s.next
    Nothing -> throw("unterminated string")
    Just((c, rest)) ->
      if c == '"' then (acc.reverse.string, rest)
      elif c != '\\' then str(rest, Cons(c, acc))
      else match rest.next
        Nothing -> throw("unterminated string")
        Just((e, rest2)) ->
          if e == 'n' then str(rest2, Cons('\n', acc))
          elif e == 't' then str(rest2, Cons('\t', acc))
          elif e == 'r' then str(rest2, Cons('\r', acc))
          elif e == 'b' then str(rest2, Cons(8.char, acc))
          elif e == 'f' then str(rest2, Cons(12.char, acc))
          elif e == 'u' then
            val (cp, rest3) = hex(rest2, 4, 0)
            if cp >= 0xD800 && cp < 0xDC00 && rest3.string.starts-with("\\u").bool then
              val (lo, rest4) = hex(rest3.advance(2), 4, 0)
              str(rest4, Cons((0x10000 + (cp - 0xD800) * 1024 + (lo - 0xDC00)).char, acc))
            else str(rest3, Cons(cp.char, acc))
          else str(rest2, Cons(e, acc))

fun is-num-char(c : char) : bool
  c.is-digit || c == '.' || c == 'e' || c == 'E' || c == '+' || c == '-'

// a number's chars, last first, and whether it is a float
fun num(s : sslice, acc : list<char>, isfloat : bool) : div (list<char>, bool, sslice)
  match s.next
    Just((c, rest)) | is-num-char(c) -> num(rest, Cons(c, acc), isfloat || c == '.' || c == 'e' || c == 'E')
    _ -> (acc, isfloat, s)

fun value(s0 : sslice) : <exn,div> (json, sslice)
  val s = ws(s0)
  match s.next
    Nothing -> throw("unexpected end")
    Just((c, rest)) ->
      if c == '{' then
        val r = ws(rest)
        match r.next
          Just(('}', r2)) -> (JObj([]), r2)
          _ -> fields(r, [])
      elif c == '[' then
        val r = ws(rest)
        match r.next
          Just((']', r2)) -> (JArr([]), r2)
          _ -> items(r, [])
      elif c == '"' then
        val (str1, r) = str(rest, [])
        (JStr(str1), r)
      elif c == 't' then (JBool(True), s.advance(4))
      elif c == 'f' then (JBool(False), s.advance(5))
      elif c == 'n' then (JNull, s.advance(4))
      else
        val (cs, isfloat, r) = num(s, [], False)
        val tok = cs.reverse.string
        if isfloat then (JFloat(tok.parse-float64.default(0.0)), r)
        else (JInt(tok.parse-int.default(0)), r)

fun fields(s : sslice, acc : list<(string, json)>) : <exn,div> (json, sslice)
  val s1 = expect(ws(s), '"')
  val (k, s2) = str(s1, [])
  val s3 = expect(ws(s2), ':')
  val (v, s4) = value(s3)
  match ws(s4).next
    Just((',', s5)) -> fields(s5, Cons((k, v), acc))
    Just(('}', s5)) -> (JObj(Cons((k, v), acc).reverse), s5)
    _ -> throw("object")

fun items(s : sslice, acc : list<json>) : <exn,div> (json, sslice)
  val (v, s1) = value(s)
  match ws(s1).next
    Just((',', s2)) -> items(s2, Cons(v, acc))
    Just((']', s2)) -> (JArr(Cons(v, acc).reverse), s2)
    _ -> throw("array")

// the UTF-8 width of a char
fun width(c : char) : int
  val cp = c.int
  if cp < 0x80 then 1 elif cp < 0x800 then 2 elif cp < 0x10000 then 3 else 4

// the length of s in UTF-8 bytes
fun utf8-length(s : string) : int
  var w := 0
  s.foreach fn(c) w := w + width(c)
  w

fun hex4(n : int) : string
  val digits = "0123456789abcdef".vector
  [n / 4096, (n / 256) % 16, (n / 16) % 16, n % 16].map(fn(d) digits.at(d).default('0')).string

// s quoted and escaped
fun quote(s : string) : string
  val plain = s.foreach-while(fn(c) if c == '"' || c == '\\' || c.int < 0x20 then Just(()) else Nothing).is-nothing
  if plain then "\"" ++ s ++ "\""
  else
    var parts := ["\""]
    s.foreach fn(c)
      val e = if c == '"' then "\\\"" elif c == '\\' then "\\\\" elif c == '\n' then "\\n"
              elif c == '\t' then "\\t" elif c == '\r' then "\\r"
              elif c.int < 0x20 then "\\u" ++ hex4(c.int)
              else c.string
      parts := Cons(e, parts)
    Cons("\"", parts).reverse-join

pub fun main()
  val text = read-text-file("input.json".path)
  val (root, _) = value(text.slice)
  var objects := 0
  var arrays := 0
  var numbers := 0
  var sum := 0
  var strings := 0
  var bytes := 0
  var bools := 0
  var nulls := 0
  fun walk(j : json) : <local<_h>,div> ()
    match j
      JNull -> nulls := nulls + 1
      JBool -> bools := bools + 1
      JInt(n) ->
        numbers := numbers + 1
        sum := sum + n
      JFloat(f) ->
        numbers := numbers + 1
        sum := sum + f.truncate.int
      JStr(s) ->
        strings := strings + 1
        bytes := bytes + utf8-length(s)
      JArr(xs) ->
        arrays := arrays + 1
        xs.foreach(walk)
      JObj(fs) ->
        objects := objects + 1
        fs.foreach fn((_, v)) walk(v)
  walk(root)
  var out := []
  fun emit(j : json) : <local<_h>,div> ()
    match j
      JNull -> out := Cons("null", out)
      JBool(b) -> out := Cons(if b then "true" else "false", out)
      JInt(n) -> out := Cons(n.show, out)
      JFloat(f) -> out := Cons(f.show, out)
      JStr(s) -> out := Cons(quote(s), out)
      JArr(xs) ->
        out := Cons("[", out)
        xs.foreach-indexed fn(i, x)
          if i > 0 then out := Cons(",", out)
          emit(x)
        out := Cons("]", out)
      JObj(fs) ->
        out := Cons("{", out)
        fs.foreach-indexed fn(i, (k, x))
          if i > 0 then out := Cons(",", out)
          out := Cons(quote(k), out)
          out := Cons(":", out)
          emit(x)
        out := Cons("}", out)
  emit(root)
  val written = out.reverse-join
  println("objects " ++ objects.show ++ " arrays " ++ arrays.show ++ " numbers " ++ numbers.show ++ " sum " ++ sum.show ++
          " strings " ++ strings.show ++ " bytes " ++ bytes.show ++ " bools " ++ bools.show ++ " nulls " ++ nulls.show)
  println("length " ++ written.count.show)
