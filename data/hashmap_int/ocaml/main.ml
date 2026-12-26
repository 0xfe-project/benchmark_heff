(* hashmap_int: the standard library's mutable Hashtbl (Hashtbl.Make on
   Int, chaining, resized by doubling), from 16 buckets. *)
module H = Hashtbl.Make (Int)

let n = 4000000

let () =
  let m = H.create 16 and x = ref 42 in
  for i = 0 to n - 1 do
    x := !x * 48271 mod 2147483647;
    H.replace m (!x mod (2 * n)) i
  done;
  let size = H.length m in
  let hits = ref 0 and sum = ref 0 in
  for _ = 0 to n - 1 do
    x := !x * 48271 mod 2147483647;
    match H.find_opt m (!x mod (2 * n)) with
    | Some v -> incr hits; sum := !sum + v
    | None -> ()
  done;
  let deleted = ref 0 in
  for _ = 1 to n / 2 do
    x := !x * 48271 mod 2147483647;
    let k = !x mod (2 * n) in
    if H.mem m k then begin H.remove m k; incr deleted end
  done;
  Printf.printf "size %d\nhits %d\nsum %d\ndeleted %d\nleft %d\n" size !hits !sum
    !deleted (H.length m)
