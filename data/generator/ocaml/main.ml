(* generator: OCaml 5 effect handlers -- each generator a function that
   performs Yield, handled into a Seq.t (the continuation resumed when the
   rest is asked for), the two pulled side by side. *)
open Effect
open Effect.Deep

type _ Effect.t += Yield : int -> unit Effect.t

let n = 80000000

let squares () = for i = 0 to n - 1 do perform (Yield (i * i mod 1000)) done

let randoms () =
  let x = ref 42 in
  for _ = 1 to n do
    x := !x * 48271 mod 2147483647;
    perform (Yield (!x mod 1000))
  done

let to_seq (f : unit -> unit) : int Seq.t =
 fun () ->
  match_with f ()
    { retc = (fun () -> Seq.Nil); exnc = raise;
      effc = (fun (type a) (e : a Effect.t) ->
        match e with
        | Yield v -> Some (fun (k : (a, _) continuation) -> Seq.Cons (v, fun () -> continue k ()))
        | _ -> None) }

let () =
  let rec go a b sum above =
    match a (), b () with
    | Seq.Cons (x, a'), Seq.Cons (y, b') -> go a' b' (sum + x * y) (if x > y then above + 1 else above)
    | _ -> (sum, above)
  in
  let sum, above = go (to_seq squares) (to_seq randoms) 0 0 in
  Printf.printf "sum %d\nabove %d\n" sum above
