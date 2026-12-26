(* product_early: OCaml 5 effects.  The product of a list [N; N-1; ...; 1; 0]
   (built once) by non-tail recursion, abandoned at the 0: perform (Done 0),
   an effect whose deep handler answers v and never resumes the
   continuation (it is discontinued, unwinding the N frames).  R times,
   each answer plus r summed. *)
open Effect
open Effect.Deep

type _ Effect.t += Done : int -> 'a Effect.t

let n = 10000
let rounds = 10000

let rec product = function
  | [] -> 1
  | 0 :: _ -> perform (Done 0)
  | y :: ys -> y * product ys

exception Abandoned

let product_of xs =
  match_with product xs
    { retc = (fun x -> x);
      exnc = (fun e -> match e with Abandoned -> 0 | e -> raise e);
      effc = (fun (type a) (e : a Effect.t) ->
        match e with
        | Done v -> Some (fun (k : (a, int) continuation) -> ignore (discontinue k Abandoned); v)
        | _ -> None) }

let () =
  let xs = List.init (n + 1) (fun i -> n - i) in
  let total = ref 0 in
  for r = 0 to rounds - 1 do
    total := !total + product_of xs + r
  done;
  Printf.printf "%d\n" !total
