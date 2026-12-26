(* resume_nontail: OCaml 5 effects.  A loop down from n performs Op i at
   each step and answers 10 at 0; its deep handler resumes, then works on
   what the resumption gave: Op x k -> operator x (continue k ()).  The
   resumptions are not in tail position, so they nest n deep.  R runs, at
   n = N + r mod 7, summed. *)
open Effect
open Effect.Deep

type _ Effect.t += Op : int -> unit Effect.t

let n = 10000
let rounds = 20000

let operator x y = abs (x - (503 * y) + 37) mod 1009

let rec loop i =
  if i = 0 then 10
  else begin
    perform (Op i);
    loop (i - 1)
  end

let run count =
  match_with loop count
    { retc = (fun x -> x);
      exnc = raise;
      effc = (fun (type a) (e : a Effect.t) ->
        match e with
        | Op x -> Some (fun (k : (a, int) continuation) -> operator x (continue k ()))
        | _ -> None) }

let () =
  let total = ref 0 in
  for r = 0 to rounds - 1 do
    total := !total + run (n + (r mod 7))
  done;
  Printf.printf "%d\n" !total
