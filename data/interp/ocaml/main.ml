(* interp: a tree-walking interpreter of a small functional language
   (numbers, variables, +, -, <, if, one-parameter lambdas, application,
   letrec of a function), environments as linked (name, value, next) cells
   searched by name, closures capturing them; runs fib 30 and tak 22 16 8
   (curried: each partial application a closure).  The AST a variant,
   matched. *)
type expr =
  | Num of int
  | Var of string
  | Add of expr * expr
  | Sub of expr * expr
  | Lt of expr * expr
  | If of expr * expr * expr
  | Lam of string * expr
  | App of expr * expr
  | LetRec of string * string * expr * expr

type value = Int of int | Clo of string option * string * expr * env
and env = Nil | Cell of string * value * env

let rec lookup e name =
  match e with
  | Nil -> failwith ("unbound " ^ name)
  | Cell (n, v, next) -> if String.equal n name then v else lookup next name

let num = function Int n -> n | Clo _ -> failwith "not a number"

let rec eval e env =
  match e with
  | Num n -> Int n
  | Var name -> lookup env name
  | Add (a, b) -> let x = num (eval a env) in Int (x + num (eval b env))
  | Sub (a, b) -> let x = num (eval a env) in Int (x - num (eval b env))
  | Lt (a, b) -> let x = num (eval a env) in Int (if x < num (eval b env) then 1 else 0)
  | If (c, t, f) -> if num (eval c env) <> 0 then eval t env else eval f env
  | Lam (p, body) -> Clo (None, p, body, env)
  | App (f, a) -> (
      let fv = eval f env in
      let av = eval a env in
      match fv with
      | Clo (None, p, body, cenv) -> eval body (Cell (p, av, cenv))
      | Clo (Some name, p, body, cenv) -> eval body (Cell (p, av, Cell (name, fv, cenv)))
      | Int _ -> failwith "not a function")
  | LetRec (name, p, body, rest) -> eval rest (Cell (name, Clo (Some name, p, body, env), env))

let app f args = List.fold_left (fun f a -> App (f, a)) f args

let () =
  let fib =
    LetRec ("fib", "n",
      If (Lt (Var "n", Num 2), Var "n", Add (app (Var "fib") [ Sub (Var "n", Num 1) ], app (Var "fib") [ Sub (Var "n", Num 2) ])),
      app (Var "fib") [ Num 30 ])
  in
  let tak_body =
    If (Lt (Var "y", Var "x"),
      app (Var "tak")
        [ app (Var "tak") [ Sub (Var "x", Num 1); Var "y"; Var "z" ];
          app (Var "tak") [ Sub (Var "y", Num 1); Var "z"; Var "x" ];
          app (Var "tak") [ Sub (Var "z", Num 1); Var "x"; Var "y" ] ],
      Var "z")
  in
  let tak = LetRec ("tak", "x", Lam ("y", Lam ("z", tak_body)), app (Var "tak") [ Num 22; Num 16; Num 8 ]) in
  Printf.printf "fib %d\n" (num (eval fib Nil));
  Printf.printf "tak %d\n" (num (eval tak Nil))
