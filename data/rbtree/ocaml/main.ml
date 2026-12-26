(* rbtree: the Perceus paper's rbtree benchmark.  A red-black tree
   (Okasaki's insertion, as Koka's rbtree.kk writes it: ins with
   balance_left and balance_right, the root set black when it was red) from
   int keys to bools: the keys N-1, N-2, .., 0 inserted in that order, the
   value of key k being k mod 10 = 0; then the nodes holding true counted
   by a fold.  An immutable variant, a new node built wherever the
   algorithm builds one (GC'd). *)

let n = 4200000

type color = Red | Black

type tree = Leaf | Node of color * tree * int * bool * tree

let is_red = function Node (Red, _, _, _, _) -> true | _ -> false

let balance_left l k v r =
  match l with
  | Node (_, Node (Red, lx, kx, vx, rx), ky, vy, ry) ->
      Node (Red, Node (Black, lx, kx, vx, rx), ky, vy, Node (Black, ry, k, v, r))
  | Node (_, ly, ky, vy, Node (Red, lx, kx, vx, rx)) ->
      Node (Red, Node (Black, ly, ky, vy, lx), kx, vx, Node (Black, rx, k, v, r))
  | Node (_, lx, kx, vx, rx) -> Node (Black, Node (Red, lx, kx, vx, rx), k, v, r)
  | Leaf -> Leaf

let balance_right l k v r =
  match r with
  | Node (_, Node (Red, lx, kx, vx, rx), ky, vy, ry) ->
      Node (Red, Node (Black, l, k, v, lx), kx, vx, Node (Black, rx, ky, vy, ry))
  | Node (_, lx, kx, vx, Node (Red, ly, ky, vy, ry)) ->
      Node (Red, Node (Black, l, k, v, lx), kx, vx, Node (Black, ly, ky, vy, ry))
  | Node (_, lx, kx, vx, rx) -> Node (Black, l, k, v, Node (Red, lx, kx, vx, rx))
  | Leaf -> Leaf

let rec ins t k v =
  match t with
  | Node (Red, l, kx, vx, r) ->
      if k < kx then Node (Red, ins l k v, kx, vx, r)
      else if k = kx then Node (Red, l, k, v, r)
      else Node (Red, l, kx, vx, ins r k v)
  | Node (Black, l, kx, vx, r) ->
      if k < kx then
        (if is_red l then balance_left (ins l k v) kx vx r
         else Node (Black, ins l k v, kx, vx, r))
      else if k = kx then Node (Black, l, k, v, r)
      else if is_red r then balance_right l kx vx (ins r k v)
      else Node (Black, l, kx, vx, ins r k v)
  | Leaf -> Node (Red, Leaf, k, v, Leaf)

let set_black = function Node (_, l, k, v, r) -> Node (Black, l, k, v, r) | t -> t

let insert t k v = if is_red t then set_black (ins t k v) else ins t k v

let rec fold t acc f =
  match t with Node (_, l, k, v, r) -> fold r (f k v (fold l acc f)) f | Leaf -> acc

(* the keys m-1, m-2, .., 0 inserted into t *)
let rec make_aux m t = if m <= 0 then t else make_aux (m - 1) (insert t (m - 1) ((m - 1) mod 10 = 0))

let count t = fold t 0 (fun _ v r -> if v then r + 1 else r)

let () = Printf.printf "%d\n" (count (make_aux n Leaf))
