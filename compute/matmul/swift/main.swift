// matmul: C = A x B, N x N matrices of Doubles, the naive O(N^3) product
// (loops i, k, j over rows kept flat in [Double]).  A(i,j) = (3i + 5j) % 17 - 8,
// B(i,j) = (7i + 2j) % 13 - 6: small integers, so every sum is exact and
// any order of the additions gives the same C.  Prints the sum of C and
// C(N/2, N/3).
let N = 1000

func main() {
  var a = [Double](repeating: 0, count: N * N)
  var b = [Double](repeating: 0, count: N * N)
  var c = [Double](repeating: 0, count: N * N)
  for i in 0..<N {
    for j in 0..<N {
      a[i * N + j] = Double((3 * i + 5 * j) % 17 - 8)
      b[i * N + j] = Double((7 * i + 2 * j) % 13 - 6)
    }
  }
  for i in 0..<N {
    for k in 0..<N {
      let aik = a[i * N + k]
      for j in 0..<N { c[i * N + j] += aik * b[k * N + j] }
    }
  }
  var sum = 0.0
  for v in c { sum += v }
  print("sum \(Int(sum)) center \(Int(c[(N / 2) * N + N / 3]))")
}

main()
