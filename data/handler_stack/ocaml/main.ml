(* handler_stack: OCaml 5 effect handlers, three stacked -- a reader (Ask),
   a writer (Tell, summed) and a state (Get / Put), the writer and the
   state passing their value along as a function -- and OCaml's own
   exceptions for the fourth. *)
open Effect
open Effect.Deep

type _ Effect.t += Ask : int Effect.t | Tell : int -> unit Effect.t
type _ Effect.t += Get : int Effect.t | Put : int -> unit Effect.t

exception Thrown of int

let n = 30000000

let step i =
  let k = perform Ask in
  let s = perform Get in
  let s2 = (s * k + i) mod 1000003 in
  perform (Put s2);
  if s2 mod 10 = 0 then perform (Tell s2);
  try if s2 mod 13 = 0 then raise (Thrown s2) else 1 with Thrown e -> 0 - (e mod 5)

let rec loop i acc = if i >= n then acc else loop (i + 1) (acc + step i)

let with_reader (v : int) f =
  match_with f ()
    { retc = (fun x -> x); exnc = raise;
      effc = (fun (type a) (e : a Effect.t) ->
        match e with
        | Ask -> Some (fun (k : (a, _) continuation) -> continue k v)
        | _ -> None) }

let with_writer (f : unit -> 'r) : 'r * int =
  let g =
    match_with f ()
      { retc = (fun x (w : int) -> (x, w)); exnc = raise;
        effc = (fun (type a) (e : a Effect.t) ->
          match e with
          | Tell v -> Some (fun (k : (a, int -> _) continuation) (w : int) -> continue k () (w + v))
          | _ -> None) }
  in
  g 0

let with_state init (f : unit -> 'r) : 'r * int =
  let g =
    match_with f ()
      { retc = (fun x (s : int) -> (x, s)); exnc = raise;
        effc = (fun (type a) (e : a Effect.t) ->
          match e with
          | Get -> Some (fun (k : (a, int -> _) continuation) (s : int) -> continue k s s)
          | Put s' -> Some (fun (k : (a, int -> _) continuation) (_ : int) -> continue k () s')
          | _ -> None) }
  in
  g init

let () =
  let (acc, told), st = with_state 1 (fun () -> with_writer (fun () -> with_reader 7 (fun () -> loop 0 0))) in
  Printf.printf "acc %d\nstate %d\ntold %d\n" acc st told
