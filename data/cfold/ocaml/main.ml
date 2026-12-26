(* cfold: the Perceus paper's cfold benchmark.  An expression tree made by
   mk(D, 1) (mk(0, v) is Var 1 if v = 0 else Val v; else
   Add (mk(n-1, v+1), mk(n-1, max(v-1, 0)))), evaluated (Var as 0); then
   reassociated (the sums and products made right-leaning chains), constant
   folded bottom up, and evaluated again.  Prints both values.  The chains
   are 2^D long and every pass recurses down them (OCaml 5's stack grows
   to 1 GB).  An immutable variant, a new node built wherever the
   algorithm builds one (GC'd). *)

let d = 21

type expr = Var of int | Val of int | Add of expr * expr | Mul of expr * expr

let rec mk n v =
  if n = 0 then (if v = 0 then Var 1 else Val v)
  else
    let l = mk (n - 1) (v + 1) in
    Add (l, mk (n - 1) (max (v - 1) 0))

let rec append_add e0 e3 = match e0 with Add (e1, e2) -> Add (e1, append_add e2 e3) | _ -> Add (e0, e3)

let rec append_mul e0 e3 = match e0 with Mul (e1, e2) -> Mul (e1, append_mul e2 e3) | _ -> Mul (e0, e3)

let rec reassoc e =
  match e with
  | Add (e1, e2) ->
      let a = reassoc e1 in
      append_add a (reassoc e2)
  | Mul (e1, e2) ->
      let a = reassoc e1 in
      append_mul a (reassoc e2)
  | _ -> e

let rec cfold e =
  match e with
  | Add (e1, e2) -> (
      let a = cfold e1 in
      let b = cfold e2 in
      match (a, b) with
      | Val a, Val b -> Val (a + b)
      | Val a, Add (e, Val b) -> Add (Val (a + b), e)
      | Val a, Add (Val b, e) -> Add (Val (a + b), e)
      | _ -> Add (a, b))
  | Mul (e1, e2) -> (
      let a = cfold e1 in
      let b = cfold e2 in
      match (a, b) with
      | Val a, Val b -> Val (a * b)
      | Val a, Mul (e, Val b) -> Mul (Val (a * b), e)
      | Val a, Mul (Val b, e) -> Mul (Val (a * b), e)
      | _ -> Mul (a, b))
  | _ -> e

let rec eval = function
  | Var _ -> 0
  | Val v -> v
  | Add (a, b) -> eval a + eval b
  | Mul (a, b) -> eval a * eval b

let () =
  let e = mk d 1 in
  Printf.printf "%d\n" (eval e);
  Printf.printf "%d\n" (eval (cfold (reassoc e)))
