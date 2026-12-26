(* int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix). *)
let steps = 200_000_000L

let rec mix x acc n =
  if Int64.compare n 0L <= 0 then Int64.add x acc
  else
    let y = Int64.add (Int64.mul x 6364136223846793005L) 1442695040888963407L in
    mix y (Int64.logxor acc (Int64.shift_right y 29)) (Int64.sub n 1L)

let () = Printf.printf "%Ld\n" (mix 1L 0L steps)
