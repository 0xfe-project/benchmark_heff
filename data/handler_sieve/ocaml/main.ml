(* handler_sieve: OCaml 5 effects, a handler per prime.  primes i n a
   performs Prime i; when i is prime it adds i and goes on under one more
   deep handler, whose arm answers false for a multiple of i and otherwise
   performs Prime e again, to the handlers outside it.  The outermost
   handler answers true.  The handlers stack pi(N) deep, and a query walks
   them newest first until a divisor. *)
open Effect
open Effect.Deep

type _ Effect.t += Prime : int -> bool Effect.t

let n = 40000

let rec primes i count a =
  if i >= count then a
  else if perform (Prime i) then
    match_with (fun () -> primes (i + 1) count (a + i)) ()
      { retc = (fun x -> x);
        exnc = raise;
        effc = (fun (type b) (eff : b Effect.t) ->
          match eff with
          | Prime e ->
              Some (fun (k : (b, int) continuation) ->
                if e mod i = 0 then continue k false else continue k (perform (Prime e)))
          | _ -> None) }
  else primes (i + 1) count a

let () =
  let sum =
    match_with (fun () -> primes 2 n 0) ()
      { retc = (fun x -> x);
        exnc = raise;
        effc = (fun (type b) (eff : b Effect.t) ->
          match eff with
          | Prime _ -> Some (fun (k : (b, int) continuation) -> continue k true)
          | _ -> None) }
  in
  Printf.printf "%d\n" sum
