// spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
// of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
// each sum over j in order; prints round(sqrt(u.v / v.v) * 1e9).  Flat
// [Double] arrays.
import Foundation

let N = 2500

@inline(__always) func a(_ i: Int, _ j: Int) -> Double { 1.0 / Double((i + j) * (i + j + 1) / 2 + i + 1) }

func av(_ v: [Double], _ out: inout [Double]) {
  for i in 0..<N {
    var s = 0.0
    for j in 0..<N { s += a(i, j) * v[j] }
    out[i] = s
  }
}

func atv(_ v: [Double], _ out: inout [Double]) {
  for i in 0..<N {
    var s = 0.0
    for j in 0..<N { s += a(j, i) * v[j] }
    out[i] = s
  }
}

func atav(_ v: [Double], _ out: inout [Double], _ tmp: inout [Double]) {
  av(v, &tmp)
  atv(tmp, &out)
}

func main() {
  var u = [Double](repeating: 1.0, count: N)
  var v = [Double](repeating: 0.0, count: N)
  var t = [Double](repeating: 0.0, count: N)
  for _ in 0..<10 {
    atav(u, &v, &t)
    atav(v, &u, &t)
  }
  var vbv = 0.0, vv = 0.0
  for i in 0..<N {
    vbv += u[i] * v[i]
    vv += v[i] * v[i]
  }
  print(Int(floor((vbv / vv).squareRoot() * 1000000000.0 + 0.5)))
}

main()
