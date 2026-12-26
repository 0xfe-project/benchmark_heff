// dynarray: Koka's vector has a fixed length, so a growable array written
// over one: a vector in a local variable and how many of its slots are
// used, the vector replaced by one twice as long (the elements copied,
// from 0, no presizing) when full; elements assigned in place
// (`a[i] := x`, the vector being unique), a pop the count less one.
val n = 20000000

// the elements of `v`, in a vector twice as long (at least 4)
fun doubled( v : vector<int> ) : vector<int>
  val len = v.length
  vector-init-total(max(4, 2 * len)) fn(i) if i < len then v.at(i).default(0) else 0

fun bench() : <div,exn> (int,int,int,int)
  var a := vector()
  var len := 0
  for(0, n - 1) fn(i)
    if len == a.length then a := doubled(a)
    a[len] := i * 2654435761 % 1000003
    len := len + 1
  for(1, len - 1) fn(i)
    a[i] := (a[i] + a[i - 1]) % 1000003
  var x := 7
  var reads := 0
  for(0, n - 1) fn(_)
    x := x * 48271 % 2147483647
    reads := reads + a[x % len]
  var popped := 0
  while { len > n / 2 }
    len := len - 1
    popped := popped + a[len]
  (len, reads, popped, a[len - 1])

pub fun main()
  val (len, reads, popped, last) = bench()
  println("len " ++ len.show)
  println("reads " ++ reads.show)
  println("popped " ++ popped.show)
  println("last " ++ last.show)
