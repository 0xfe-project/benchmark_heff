(* closures: R rounds; each makes K fresh closures (a list of
   fun v -> ... capturing j and r), threads x through them, composes
   them into one g (closures capturing closures) and adds g(r) to the
   total. *)
let k = 1000
let r_rounds = 20000
let m = 1000003

let () =
  let x = ref 1 and total = ref 0 in
  for r = 0 to r_rounds - 1 do
    let fs = List.init k (fun j -> fun v -> (v * (j mod 7 + 1) + j + r) mod m) in
    List.iter (fun f -> x := f !x) fs;
    let g = List.fold_left (fun g f -> fun v -> f (g v)) (fun v -> v) fs in
    total := (!total + g r) mod m
  done;
  Printf.printf "x %d\ntotal %d\n" !x !total
