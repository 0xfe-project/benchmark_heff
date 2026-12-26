(* list_pipeline: lists, List.init / map / filter / fold_left. *)
let n = 1000000
let rounds = 100

let () =
  let total = ref 0 in
  for r = 0 to rounds - 1 do
    let xs = List.init n (fun i -> i) in
    let ys = List.map (fun x -> (x * x + r) mod 1000003) xs in
    let zs = List.filter (fun y -> y mod 3 <> 0) ys in
    let ws = List.map (fun z -> z * 2 + 1) zs in
    total := !total + List.fold_left ( + ) 0 ws + List.length zs
  done;
  Printf.printf "total %d\n" !total
