// opt_floats: 50M steps, each making a maybe<float64> (Nothing when
// i % 7 == 0, else Just((i % 1000) / (i % 7))) and an either<int64,float64>
// (Left x, x a wrapping 64-bit LCG, when i % 3 == 0, else
// Right((i % 512) * 0.25)), each taken apart twice: Lefts xor'd into an
// int64, the Just and then the Right added to a float64, the Nothings
// counted.  std's generic maybe and either.
module main

import std/num/int64
import std/num/float64

val steps = 50000000

fun next(x : int64) : int64
  x * 6364136223846793005.int64 + 1442695040888963407.int64

fun ratio(i : int) : maybe<float64>
  if i % 7 == 0 then Nothing else Just((i % 1000).float64 / (i % 7).float64)

fun pick(x : int64, i : int) : either<int64,float64>
  if i % 3 == 0 then Left(x) else Right((i % 512).float64 * 0.25)

fun or-zero(m : maybe<float64>) : float64
  match m
    Nothing -> 0.0
    Just(f) -> f

fun nothings(n : int, m : maybe<float64>) : int
  match m
    Nothing -> n + 1
    Just -> n

fun lefts(acc : int64, e : either<int64,float64>) : int64
  match e
    Left(n) -> acc.xor(n)
    Right -> acc

fun rights(acc : float64, e : either<int64,float64>) : float64
  match e
    Left -> acc
    Right(f) -> acc + f

fun loop(i : int, x : int64, ints : int64, floats : float64, noth : int) : div (int64, float64, int)
  if i == steps then (ints, floats, noth)
  else
    val y = next(x)
    val e = pick(y, i)
    val m = ratio(i)
    loop(i + 1, y, lefts(ints, e), rights(floats + or-zero(m), e), nothings(noth, m))

pub fun main()
  val (ints, floats, noth) = loop(0, 1.int64, 0.int64, 0.0, 0)
  println("check " ++ ints.show ++ " " ++ floats.floor.int.show ++ " " ++ noth.show)
