(* int-int64-mixed: an int counter hashed into an Int64 (FNV-1a style),
   bits of the hash added back to an int sum (OCaml's int is 63 bits; the
   sum never outgrows it). *)
let steps = 200_000_000

let rec loop i n h acc =
  if i >= n then Printf.printf "%d %Ld\n" acc h
  else
    let h2 = Int64.mul (Int64.logxor h (Int64.of_int i)) 1099511628211L in
    let lo = Int64.to_int (Int64.logand (Int64.shift_right h2 20) 1023L) in
    loop (i + 1) n h2 (acc + lo + (i mod 7))

let () = loop 0 steps (-3750763034362895579L) 0
