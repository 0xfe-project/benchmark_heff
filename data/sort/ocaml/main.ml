(* sort: the library's sort (Array.sort) of 1M ints, 300k strings ("s" and
   a number, by bytes) and 500k records (by key, then id descending), all
   drawn from one MINSTD stream (x = x * 48271 mod 2147483647, from 42).
   Each sorted sequence's checksum: the sum of (rank + 1) * value mod 1e9+7
   (a string's value its number, a record's its id). *)
type record = { key : int; id : int }

let m = 1000000007

let () =
  let x = ref 42 in
  let next () = x := !x * 48271 mod 2147483647; !x in
  let ints = Array.init 1000000 (fun _ -> next ()) in
  let strs = Array.init 300000 (fun _ -> "s" ^ string_of_int (next ())) in
  let recs = Array.init 500000 (fun i -> { key = next () mod 1000; id = i }) in
  Array.sort compare ints;
  Array.sort String.compare strs;
  Array.sort (fun a b -> if a.key <> b.key then compare a.key b.key else compare b.id a.id) recs;
  let check f a = snd (Array.fold_left (fun (i, c) v -> (i + 1, (c + ((i + 1) * f v)) mod m)) (0, 0) a) in
  Printf.printf "ints %d\nstrings %d\nrecords %d\n" (check (fun v -> v) ints)
    (check (fun s -> int_of_string (String.sub s 1 (String.length s - 1))) strs)
    (check (fun r -> r.id) recs)
