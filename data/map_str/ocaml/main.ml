(* map_str: the standard library's persistent Map (AVL), String keys "k<decimal>". *)
module M = Map.Make (String)

let n = 1000000

let () =
  let x = ref 42 and m = ref M.empty in
  for i = 0 to n - 1 do
    x := !x * 48271 mod 2147483647;
    m := M.add ("k" ^ string_of_int (!x mod (2 * n))) i !m
  done;
  let hits = ref 0 and sum = ref 0 in
  for _ = 0 to n - 1 do
    x := !x * 48271 mod 2147483647;
    match M.find_opt ("k" ^ string_of_int (!x mod (2 * n))) !m with
    | Some v -> incr hits; sum := !sum + v
    | None -> ()
  done;
  Printf.printf "size %d\nhits %d\nsum %d\n" (M.cardinal !m) !hits !sum
