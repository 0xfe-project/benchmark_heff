(* persistent_map: the standard library's persistent map, Map.Make (Int)
   (an AVL tree, path copying): 300k inserts of MINSTD keys x mod 1M
   (x = x * 48271 mod 2147483647, from 42), the version kept, then 150k
   deletes; 300k more keys looked up in both versions.  Prints both sizes,
   both hit counts and the sum of the last version's values. *)
module M = Map.Make (Int)

let n = 300000

let () =
  let x = ref 42 in
  let next () = x := !x * 48271 mod 2147483647; !x in
  let m = ref M.empty in
  for i = 0 to n - 1 do m := M.add (next () mod 1000000) i !m done;
  let v1 = !m in
  for _ = 1 to n / 2 do m := M.remove (next () mod 1000000) !m done;
  let h1 = ref 0 and h2 = ref 0 in
  for _ = 1 to n do
    let k = next () mod 1000000 in
    if M.mem k v1 then incr h1;
    if M.mem k !m then incr h2
  done;
  Printf.printf "size1 %d size2 %d hits1 %d hits2 %d sum %d\n" (M.cardinal v1) (M.cardinal !m) !h1 !h2 (M.fold (fun _ v s -> s + v) !m 0)
