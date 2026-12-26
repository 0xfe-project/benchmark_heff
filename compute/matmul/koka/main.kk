// matmul: C = A x B, N x N matrices of doubles, the naive O(N^3) product
// (loops i, k, j over rows kept flat).  A(i,j) = (3i + 5j) % 17 - 8,
// B(i,j) = (7i + 2j) % 13 - 6: small integers, so every sum is exact and
// any order of the additions gives the same C.  Prints the sum of C and
// C(N/2, N/3).
module main

import std/num/float64

val n = 1000

fun product(a : vector<float64>, b : vector<float64>) : exn vector<float64>
  var c := vector(n * n, 0.0)
  for(0, n - 1) fn(i)
    for(0, n - 1) fn(k)
      val aik = a[i * n + k]
      for(0, n - 1) fn(j)
        c[i * n + j] := c[i * n + j] + aik * b[k * n + j]
  c

pub fun main()
  val a = vector-init(n * n, fn(ij) ((3 * (ij / n) + 5 * (ij % n)) % 17 - 8).float64)
  val b = vector-init(n * n, fn(ij) ((7 * (ij / n) + 2 * (ij % n)) % 13 - 6).float64)
  val c = product(a, b)
  var sum := 0.0
  c.foreach fn(x) sum := sum + x
  println("sum " ++ sum.int.show ++ " center " ++ c[(n / 2) * n + n / 3].int.show)
