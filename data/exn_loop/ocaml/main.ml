(* exn_loop: OCaml's own exceptions, raise and try ... with. *)
exception Fail of int

let n = 200000000

let[@inline never] validate i = if i mod 3 = 0 then raise (Fail (i mod 7)) else i mod 1000

let () =
  let acc = ref 0 in
  for i = 0 to n - 1 do
    let v = try validate i with Fail e -> 0 - e in
    acc := !acc + v
  done;
  Printf.printf "sum %d\n" !acc
