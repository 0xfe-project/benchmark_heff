// state_count: 80M steps of `s <- get; put ((s*31+i) % 1000003)` from
// state 1, get and put the operations of a user-defined `state` effect,
// handled by the usual Koka state handler (the state a local variable of
// the handler; get and put tail-resumptive `fun` operations).
module main

effect state
  fun get() : int
  fun put(s : int) : ()

val n = 80000000

fun counting(i : int) : <state,div> int
  if i >= n then get()
  else
    val s = get()
    put((s * 31 + i) % 1000003)
    counting(i + 1)

fun run-state(init : int, action : () -> <state|e> a) : e a
  var s := init
  with handler
    fun get() s
    fun put(x) s := x
  action()

pub fun main()
  println("state " ++ run-state(1, { counting(0) }).show)
