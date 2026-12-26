// int-int64-mixed: an Int counter hashed into an Int64 (FNV-1a style,
// h = (h ^ i) * prime, wrapping), bits of the hash added back to an Int
// sum: an Int <-> Int64 conversion each way each step.  heff's Int is
// unbounded; here Swift's Int (64-bit, overflow-checked), which the sum
// never outgrows.
let STEPS = 200_000_000

func main() {
  var h: Int64 = -3750763034362895579
  var acc = 0
  for i in 0..<STEPS {
    h = (h ^ Int64(i)) &* 1099511628211
    let lo = Int((h >> 20) & 1023)
    acc = acc + lo + i % 7
  }
  print("\(acc) \(h)")
}

main()
