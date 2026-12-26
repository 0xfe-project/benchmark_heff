(* int64_tree: an immutable unbalanced binary search tree of Int64 keys
   (each key boxed), inserted into by path copying, as the heff version
   does. *)
type tree = Leaf | Node of tree * int64 * tree

let count = 1_000_000

let next x = Int64.add (Int64.mul x 6364136223846793005L) 1442695040888963407L

let rec insert k = function
  | Leaf -> Node (Leaf, k, Leaf)
  | Node (l, m, r) as t ->
      if Int64.compare k m < 0 then Node (insert k l, m, r)
      else if Int64.compare m k < 0 then Node (l, m, insert k r)
      else t

let rec member k = function
  | Leaf -> false
  | Node (l, m, r) ->
      if Int64.compare k m < 0 then member k l
      else if Int64.compare m k < 0 then member k r
      else true

let rec sum acc = function
  | Leaf -> acc
  | Node (l, k, r) -> sum (Int64.add (sum acc l) k) r

let () =
  let rec build i x t = if i = count then t else let y = next x in build (i + 1) y (insert y t) in
  let t = build 0 1L Leaf in
  let rec found i x n = if i = count then n else let y = next x in found (i + 1) y (if member y t then n + 1 else n) in
  let hits = found 0 1L 0 + found 0 2L 0 in
  Printf.printf "check %d %Ld\n" hits (sum 0L t)
