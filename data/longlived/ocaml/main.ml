(* longlived: a heap of many small long-lived objects: 1M records (id, a
   name string of its own, a score) live for the whole run, and 10 passes
   each replace every record by a new one ({r with score}) -- 10M records
   made and dropped while the 1M others live in the major heap.  Prints the
   count, the names' total length and the scores' sum. *)
type rec_ = { id : int; name : string; score : int }

let n = 1000000
let passes = 10

let () =
  let x = ref 42 in
  let recs = Array.init n (fun i -> x := !x * 48271 mod 2147483647; { id = i; name = "item" ^ string_of_int i; score = !x mod 1000 }) in
  for p = 0 to passes - 1 do
    for i = 0 to n - 1 do
      let old = recs.(i) in
      recs.(i) <- { old with score = ((old.score * 31) + i + p) mod 1000003 }
    done
  done;
  let names = Array.fold_left (fun s r -> s + String.length r.name) 0 recs in
  let sum = Array.fold_left (fun s r -> s + r.score) 0 recs in
  ignore (Array.fold_left (fun m r -> max m r.id) 0 recs);
  Printf.printf "records %d names %d checksum %d\n" n names sum
