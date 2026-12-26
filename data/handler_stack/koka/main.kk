// handler_stack: 30M steps with four effects stacked, each a user-defined
// Koka effect with its own handler: a reader (ask, answering 7), a writer
// (tell, summed into the handler's local variable), a state (get/put, the
// handler's local variable) and an exception (raise, a final ctl handler
// around each guarded test); prints acc, the final state and the sum told.
module main

effect reader
  fun ask() : int

effect writer
  fun tell(x : int) : ()

effect state
  fun get() : int
  fun put(s : int) : ()

effect raise
  ctl raise(e : int) : a

val n = 30000000

fun guarded(s2 : int) : raise int
  if s2 % 13 == 0 then raise(s2) else 1

fun step(i : int) : <reader,state,writer> int
  val k = ask()
  val s = get()
  val s2 = (s * k + i) % 1000003
  put(s2)
  if s2 % 10 == 0 then tell(s2)
  with final ctl raise(e) 0 - (e % 5)
  guarded(s2)

fun loop(i : int, acc : int) : <reader,state,writer,div> int
  if i >= n then acc else loop(i + 1, acc + step(i))

fun with-reader(v : int, action : () -> <reader|e> a) : e a
  with fun ask() v
  action()

fun with-writer(action : () -> <writer|e> a) : e (a, int)
  var w := 0
  with handler
    return(x) (x, w)
    fun tell(x) w := w + x
  action()

fun with-state(init : int, action : () -> <state|e> a) : e (a, int)
  var s := init
  with handler
    return(x) (x, s)
    fun get() s
    fun put(x) s := x
  action()

pub fun main()
  val ((acc, told), st) = with-state(1) { with-writer { with-reader(7) { loop(0, 0) } } }
  println("acc " ++ acc.show)
  println("state " ++ st.show)
  println("told " ++ told.show)
