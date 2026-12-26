(* simplify: random expression trees (constants, x, +, -, *, negation;
   drawn from MINSTD, x = x * 48271 mod 2147483647 from 42), each one's
   derivative by x (raw, sharing its subtrees), then that simplified bottom
   up by rewriting (constant folding mod 1000003, x+0, x*1, x*0, --x); the
   sizes of the three and the simplified one's value at x = 3 summed over
   the trees.  Nodes a variant, matched. *)
type e = Const of int | Var | Add of e * e | Sub of e * e | Mul of e * e | Neg of e

let m = 1000003
let trees = 3000
let depth = 14
let seed = ref 42
let next () = seed := !seed * 48271 mod 2147483647; !seed

let rec gen d =
  let x = next () in
  if d = 0 || x mod 6 = 0 then (let y = next () in if y mod 3 = 0 then Var else Const (y mod 10))
  else
    match x mod 4 with
    | 0 -> Neg (gen (d - 1))
    | op ->
        let a = gen (d - 1) in
        let b = gen (d - 1) in
        if op = 1 then Add (a, b) else if op = 2 then Sub (a, b) else Mul (a, b)

let rec deriv = function
  | Const _ -> Const 0
  | Var -> Const 1
  | Add (a, b) -> Add (deriv a, deriv b)
  | Sub (a, b) -> Sub (deriv a, deriv b)
  | Mul (a, b) -> Add (Mul (deriv a, b), Mul (a, deriv b))
  | Neg a -> Neg (deriv a)

let add a b = match (a, b) with Const x, Const y -> Const ((x + y) mod m) | Const 0, _ -> b | _, Const 0 -> a | _ -> Add (a, b)
let sub a b = match (a, b) with Const x, Const y -> Const ((((x - y) mod m) + m) mod m) | _, Const 0 -> a | _ -> Sub (a, b)

let mul a b =
  match (a, b) with
  | Const x, Const y -> Const (x * y mod m)
  | Const 0, _ | _, Const 0 -> Const 0
  | Const 1, _ -> b
  | _, Const 1 -> a
  | _ -> Mul (a, b)

let neg a = match a with Const x -> Const ((m - x) mod m) | Neg y -> y | _ -> Neg a

let rec simplify = function
  | Add (a, b) -> add (simplify a) (simplify b)
  | Sub (a, b) -> sub (simplify a) (simplify b)
  | Mul (a, b) -> mul (simplify a) (simplify b)
  | Neg a -> neg (simplify a)
  | e -> e

let rec size = function Add (a, b) | Sub (a, b) | Mul (a, b) -> 1 + size a + size b | Neg a -> 1 + size a | _ -> 1

let rec value = function
  | Const c -> c
  | Var -> 3
  | Add (a, b) -> (value a + value b) mod m
  | Sub (a, b) -> (((value a - value b) mod m) + m) mod m
  | Mul (a, b) -> value a * value b mod m
  | Neg a -> (m - value a) mod m

let () =
  let se = ref 0 and sd = ref 0 and ss = ref 0 and ev = ref 0 in
  for _ = 1 to trees do
    let e = gen depth in
    let d = deriv e in
    let s = simplify d in
    se := !se + size e;
    sd := !sd + size d;
    ss := !ss + size s;
    ev := (!ev + value s) mod m
  done;
  Printf.printf "trees %d sizes %d %d %d eval %d\n" trees !se !sd !ss !ev
