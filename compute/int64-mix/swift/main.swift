// int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix).
// Int64 with the wrapping operators (&* &+); >> on Int64 is arithmetic, as
// heff's Int64 shiftR is.
let STEPS: Int64 = 200_000_000

func mix(_ x0: Int64, _ acc0: Int64, _ n0: Int64) -> Int64 {
  var x = x0, acc = acc0, n = n0
  while n > 0 {
    let y = x &* 6364136223846793005 &+ 1442695040888963407
    acc ^= y >> 29
    x = y
    n -= 1
  }
  return x &+ acc
}

print(mix(1, 0, STEPS))
