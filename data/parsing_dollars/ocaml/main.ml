(* parsing_dollars: OCaml 5 effects, three of them: Read (the next
   character), Emit (a line's count), Stop (never returns).  parse
   performs them; feed's deep handler makes the characters on demand
   from its own i, j (for i in 1..n, a '\n' then i '$'s, then one more
   '\n'; past that it performs Stop); catch's handler ends the parse on
   Stop, and sum's adds up what is emitted. *)
open Effect
open Effect.Deep

type empty = |

type _ Effect.t +=
  | Read : char Effect.t
  | Emit : int -> unit Effect.t
  | Stop : empty Effect.t

let n = 30000

let read () = perform Read
let emit a = perform (Emit a)
let stop () = match perform Stop with _ -> .

let rec parse a =
  match read () with
  | '$' -> parse (a + 1)
  | '\n' -> emit a; parse 0
  | _ -> stop ()

let feed n action =
  let i = ref 0 and j = ref 0 in
  try_with action ()
    { effc = fun (type a) (e : a Effect.t) ->
        match e with
        | Read -> Some (fun (k : (a, _) continuation) ->
            if !i > n then stop ()
            else if !j = 0 then (incr i; j := !i; continue k '\n')
            else (decr j; continue k '$'))
        | _ -> None }

let catch action =
  try_with action ()
    { effc = fun (type a) (e : a Effect.t) ->
        match e with
        | Stop -> Some (fun (_ : (a, _) continuation) -> ())
        | _ -> None }

let sum action =
  let total = ref 0 in
  try_with action ()
    { effc = fun (type a) (e : a Effect.t) ->
        match e with
        | Emit v -> Some (fun (k : (a, _) continuation) -> total := !total + v; continue k ())
        | _ -> None };
  !total

let () =
  Printf.printf "%d\n" (sum (fun () -> catch (fun () -> feed n (fun () -> parse 0))))
