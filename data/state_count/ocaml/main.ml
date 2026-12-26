(* state_count: OCaml 5 effect handlers -- Get and Put performed, a deep
   handler passing the state along (each operation's continuation a
   function of the state). *)
open Effect
open Effect.Deep

type _ Effect.t += Get : int Effect.t | Put : int -> unit Effect.t

let n = 80000000

let rec counting i =
  if i >= n then perform Get
  else begin
    let s = perform Get in
    perform (Put ((s * 31 + i) mod 1000003));
    counting (i + 1)
  end

let run_state (f : unit -> int) (init : int) : int =
  let g =
    match_with f ()
      { retc = (fun x _ -> x);
        exnc = raise;
        effc = (fun (type a) (e : a Effect.t) ->
          match e with
          | Get -> Some (fun (k : (a, int -> int) continuation) -> fun (s : int) -> continue k s s)
          | Put s' -> Some (fun (k : (a, int -> int) continuation) -> fun _ -> continue k () s')
          | _ -> None) }
  in
  g init

let () = Printf.printf "state %d\n" (run_state (fun () -> counting 0) 1)
