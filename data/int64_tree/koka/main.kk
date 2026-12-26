// int64_tree: an unbalanced binary search tree of int64 keys
// (type tree = Leaf | Node(l, k : int64, r)): 1,000,000 keys of a wrapping
// 64-bit LCG from x = 1 inserted by path copying (a node reused in place
// where it is unique), then the keys of that sequence and of the one from
// x = 2 looked for; prints the nkeys found and the wrapping sum of the keys.
module main

import std/num/int64

type tree
  Leaf
  Node(l : tree, k : int64, r : tree)

val nkeys = 1000000

fun next(x : int64) : int64
  x * 6364136223846793005.int64 + 1442695040888963407.int64

fun insert(t : tree, k : int64) : tree
  match t
    Leaf -> Node(Leaf, k, Leaf)
    Node(l, m, r) ->
      if k < m then Node(insert(l, k), m, r)
      elif m < k then Node(l, m, insert(r, k))
      else t

fun member(t : tree, k : int64) : bool
  match t
    Leaf -> False
    Node(l, m, r) ->
      if k < m then member(l, k)
      elif m < k then member(r, k)
      else True

fun sum(t : tree, acc : int64) : int64
  match t
    Leaf -> acc
    Node(l, k, r) -> sum(r, sum(l, acc) + k)

fun build(i : int, x : int64, t : tree) : div tree
  if i == nkeys then t
  else
    val y = next(x)
    build(i + 1, y, insert(t, y))

fun found(t : tree, i : int, x : int64, n : int) : div int
  if i == nkeys then n
  else
    val y = next(x)
    found(t, i + 1, y, if member(t, y) then n + 1 else n)

pub fun main()
  val t = build(0, 1.int64, Leaf)
  val hits = found(t, 0, 1.int64, 0) + found(t, 0, 2.int64, 0)
  println("check " ++ hits.show ++ " " ++ sum(t, 0.int64).show)
