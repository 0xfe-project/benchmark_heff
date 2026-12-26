(* tree_explore: every root-to-leaf path of a tree of depth N (its subtrees
   shared, make n = Node (t, n, t) with t = make (n-1)) walked depth first,
   left (true) first.  OCaml 5's continuations are one-shot, so this is the
   direct version of the choose/get/put program: at each node the state (a
   ref) becomes operator s v, not restored when the walk backtracks; a leaf
   gives the state as a one-element list, and each node maps its subtree's
   list by operator v and appends the true branch's and the false
   branch's.  Its maximum is the state the next of 10 rounds starts from. *)
let n = 21

type tree = Leaf | Node of tree * int * tree

let operator x y = abs (x - 503 * y + 37) mod 1009

let rec make k = if k = 0 then Leaf else let t = make (k - 1) in Node (t, k, t)

let state = ref 0

let rec explore = function
  | Leaf -> [ !state ]
  | Node (l, v, r) ->
      let branch child =
        state := operator !state v;
        List.map (operator v) (explore child)
      in
      let a = branch l in
      let b = branch r in
      a @ b

let () =
  let tree = make n in
  for _ = 1 to 10 do
    match explore tree with
    | x :: xs -> state := List.fold_left max x xs
    | [] -> ()
  done;
  Printf.printf "%d\n" !state
