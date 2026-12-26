// fannkuch: the benchmarks game's fannkuch-redux, sequential: every
// permutation of 0..N-1 (in the game's order), each one's flips (the
// prefix up to the first element reversed until it is 0) counted; the
// checksum (flips added for even permutations, subtracted for odd) and the
// most flips.
module main

val n = 10

// (checksum, maxflips)
fun fannkuch() : <div,exn> (int, int)
  var perm := vector(n, 0)
  var perm1 := vector-init(n, fn(i) i)
  var count := vector(n, 0)
  var maxflips := 0
  var checksum := 0
  var permcount := 0
  var r := n
  var done := False
  var flips := 0
  var i := 0
  var j := 0
  var next := False
  while { !done }
    while { r != 1 }
      count[r - 1] := r
      r := r - 1
    for(0, n - 1) fn(x)
      perm[x] := perm1[x]
    flips := 0
    while { perm[0] != 0 }
      val k = perm[0]
      i := 0
      j := k
      while { i < j }
        val t = perm[i]
        perm[i] := perm[j]
        perm[j] := t
        i := i + 1
        j := j - 1
      flips := flips + 1
    if flips > maxflips then maxflips := flips
    checksum := (if permcount % 2 == 0 then checksum + flips else checksum - flips)
    next := False
    while { !next && !done }
      if r == n then done := True
      else
        val perm0 = perm1[0]
        for(0, r - 1) fn(x)
          perm1[x] := perm1[x + 1]
        perm1[r] := perm0
        count[r] := count[r] - 1
        if count[r] > 0 then next := True
        else r := r + 1
    permcount := permcount + 1
  (checksum, maxflips)

pub fun main()
  val (checksum, maxflips) = fannkuch()
  println(checksum.show ++ "\nPfannkuchen(" ++ n.show ++ ") = " ++ maxflips.show)
