// spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
// of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
// each sum over j in order; prints round(sqrt(u.v / v.v) * 1e9).  The
// vectors are vector<float64>s, each product a new one made by vector-init.
module main

import std/num/float64

val n = 2500

fun a(i : int, j : int) : float64
  1.0 / ((i + j) * (i + j + 1) / 2 + i + 1).float64

// sum over j of a(i, j) * v[j], or a(j, i) * v[j] when transposed
fun row-sum(v : vector<float64>, i : int, transposed : bool, j : int, s : float64) : <div,exn> float64
  if j >= n then s
  else
    val aij = if transposed then a(j, i) else a(i, j)
    row-sum(v, i, transposed, j + 1, s + aij * v[j])

fun av(v : vector<float64>) : <div,exn> vector<float64>
  vector-init(n, fn(i) row-sum(v, i, False, 0, 0.0))

fun atv(v : vector<float64>) : <div,exn> vector<float64>
  vector-init(n, fn(i) row-sum(v, i, True, 0, 0.0))

fun atav(v : vector<float64>) : <div,exn> vector<float64>
  atv(av(v))

fun rounds(k : int, u : vector<float64>) : <div,exn> (vector<float64>, vector<float64>)
  val v = atav(u)
  val u2 = atav(v)
  if k <= 1 then (u2, v) else rounds(k - 1, u2)

fun dot(x : vector<float64>, y : vector<float64>) : <div,exn> float64
  fun go(i : int, s : float64) : <div,exn> float64
    if i >= n then s else go(i + 1, s + x[i] * y[i])
  go(0, 0.0)

pub fun main()
  val (u, v) = rounds(10, vector(n, 1.0))
  val vbv = dot(u, v)
  val vv = dot(v, v)
  println(floor(sqrt(vbv / vv) * 1000000000.0 + 0.5).int.show)
