// primes: the primes below N counted by a sieve of Eratosthenes over a
// flag for each number (True, perhaps prime): for each p from 2 while
// p * p < N whose flag is still True, its multiples from p * p crossed off;
// then the flags from 2 on counted.  Koka has no byte arrays: the sieve is
// a vector<bool> (a word per entry), held in a local var and changed in
// place by index assignment (it is unique, so never copied).
module main

val limit = 5_000_000

fun count-primes() : <div,exn> int
  var sieve := vector(limit, True)
  var p := 2
  var j := 0
  while { p * p < limit }
    if sieve[p] then
      j := p * p
      while { j < limit }
        sieve[j] := False
        j := j + p
    p := p + 1
  var acc := 0
  for(2, limit - 1) fn(i)
    if sieve[i] then acc := acc + 1
  acc

pub fun main()
  println(count-primes().show)
