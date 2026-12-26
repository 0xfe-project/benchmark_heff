// parsing_dollars: Koka effect handlers, three effects: read (the next
// character, a tail-resumptive `fun`), emit (a line's count, `fun`) and
// stop (`ctl`, never resumed).  feed handles read from its own local
// vars i, j (for i in 1..n, a '\n' then i '$'s, then one more '\n';
// past that it performs stop); catch handles stop by ending the parse,
// and sum adds up what is emitted.
effect read
  fun read() : char

effect emit
  fun emit(e : int) : ()

effect stop
  ctl stop() : a

val n = 30000

fun parse(a : int) : <read, emit, stop, div> ()
  val c = read()
  if c == '$' then parse(a + 1)
  elif c == '\n' then
    emit(a)
    parse(0)
  else stop()

fun feed(count : int, action : () -> <read, stop|e> ()) : <stop|e> ()
  var i := 0
  var j := 0
  with fun read()
    if i > count then stop()
    elif j == 0 then
      i := i + 1
      j := i
      '\n'
    else
      j := j - 1
      '$'
  action()

fun catch(action : () -> <stop|e> ()) : e ()
  with ctl stop() ()
  action()

fun sum(action : () -> <emit|e> ()) : e int
  var total := 0
  with fun emit(e) total := total + e
  action()
  total

fun main()
  println(sum { catch { feed(n) { parse(0) } } }.show)
