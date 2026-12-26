// fannkuch: the benchmarks game's fannkuch-redux, sequential: every
// permutation of 0..N-1 (in the game's order), each one's flips (the
// prefix up to the first element reversed until it is 0) counted; the
// checksum (flips added for even permutations, subtracted for odd) and the
// most flips.
let N = 10

func fannkuch(_ n: Int) -> (checksum: Int, maxflips: Int) {
  var perm = [Int](repeating: 0, count: n)
  var perm1 = [Int](0..<n)
  var count = [Int](repeating: 0, count: n)
  var maxflips = 0, checksum = 0, permcount = 0, r = n
  while true {
    while r != 1 { count[r - 1] = r; r -= 1 }
    for i in 0..<n { perm[i] = perm1[i] }
    var flips = 0
    while true {
      let k = perm[0]
      if k == 0 { break }
      var i = 0, j = k
      while i < j { perm.swapAt(i, j); i += 1; j -= 1 }
      flips += 1
    }
    if flips > maxflips { maxflips = flips }
    checksum += permcount % 2 == 0 ? flips : -flips
    while true {
      if r == n { return (checksum, maxflips) }
      let perm0 = perm1[0]
      for i in 0..<r { perm1[i] = perm1[i + 1] }
      perm1[r] = perm0
      count[r] -= 1
      if count[r] > 0 { break }
      r += 1
    }
    permcount += 1
  }
}

let (checksum, maxflips) = fannkuch(N)
print("\(checksum)\nPfannkuchen(\(N)) = \(maxflips)")
