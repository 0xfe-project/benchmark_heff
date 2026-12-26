(* components: a pipeline of K components of six kinds behind one
   interface, T ticks of a MINSTD value pushed through it.  A component
   is an object-as-closure: an int -> int made by a make_* function,
   its state in refs (or an array) in its environment; Threshold holds
   an on_fire closure capturing the one shared mutable stats record,
   Map an f closure capturing a and b. *)
let k = 1000
let t = 100000
let m = 1000003

let seed = ref 11
let next () = seed := !seed * 48271 mod 2147483647; !seed

type stats = { mutable fired : int; mutable fired_sum : int }

let make_counter () =
  let n = ref 0 in
  fun x -> incr n; (x + !n) mod m

let make_scale a = fun x -> x * a mod m

let make_accumulate () =
  let acc = ref 0 in
  fun x -> acc := (!acc + x) mod m; !acc

let make_threshold limit on_fire =
  fun x -> if x > limit then on_fire x; x

let make_delay () =
  let ring = Array.make 4 0 and pos = ref 0 in
  fun x ->
    let out = ring.(!pos) in
    ring.(!pos) <- x;
    pos := (!pos + 1) mod 4;
    out

let make_map f = fun x -> f x

let () =
  let stats = { fired = 0; fired_sum = 0 } in
  let make _ =
    let r = next () in
    let a = r / 6 mod 1000 + 1 and b = r / 6000 mod 1000 in
    match r mod 6 with
    | 0 -> make_counter ()
    | 1 -> make_scale a
    | 2 -> make_accumulate ()
    | 3 ->
      make_threshold (a * 1000) (fun x ->
          stats.fired <- stats.fired + 1;
          stats.fired_sum <- (stats.fired_sum + x * a) mod m)
    | 4 -> make_delay ()
    | _ -> make_map (fun v -> (v * a + b) mod m)
  in
  let pipeline = List.init k make in
  let total = ref 0 in
  for _ = 1 to t do
    let x = List.fold_left (fun x step -> step x) (next () mod m) pipeline in
    total := (!total + x) mod m
  done;
  Printf.printf "total %d\nfired %d\nfiredsum %d\n" !total stats.fired stats.fired_sum
