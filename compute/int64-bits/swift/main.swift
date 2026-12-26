// int64-bits: xorshift64 stream, SWAR popcount and bit reversal by hand
// (no builtins), STEPS values.  Prints the sum of the counts and a hash of
// the reversals (h = h * 31 ^ reverse(x)), all on UInt64 with wrapping
// operators.
let STEPS = 125_000_000

@inline(__always) func xorshift(_ x0: UInt64) -> UInt64 {
  var x = x0
  x ^= x << 13
  x ^= x >> 7
  x ^= x << 17
  return x
}

@inline(__always) func popcount(_ x: UInt64) -> UInt64 {
  let a = x &- ((x >> 1) & 0x5555555555555555)
  let b = (a & 0x3333333333333333) &+ ((a >> 2) & 0x3333333333333333)
  let c = (b &+ (b >> 4)) & 0x0F0F0F0F0F0F0F0F
  return (c &* 0x0101010101010101) >> 56
}

@inline(__always) func reverse(_ x0: UInt64) -> UInt64 {
  var x = x0
  x = ((x >> 1) & 0x5555555555555555) | ((x & 0x5555555555555555) << 1)
  x = ((x >> 2) & 0x3333333333333333) | ((x & 0x3333333333333333) << 2)
  x = ((x >> 4) & 0x0F0F0F0F0F0F0F0F) | ((x & 0x0F0F0F0F0F0F0F0F) << 4)
  x = ((x >> 8) & 0x00FF00FF00FF00FF) | ((x & 0x00FF00FF00FF00FF) << 8)
  x = ((x >> 16) & 0x0000FFFF0000FFFF) | ((x & 0x0000FFFF0000FFFF) << 16)
  return (x >> 32) | (x << 32)
}

func main() {
  var x: UInt64 = 88172645463325252, pop: UInt64 = 0, h: UInt64 = 0
  for _ in 0..<STEPS {
    x = xorshift(x)
    pop &+= popcount(x)
    h = (h &* 31) ^ reverse(x)
  }
  print("\(pop) \(h)")
}

main()
