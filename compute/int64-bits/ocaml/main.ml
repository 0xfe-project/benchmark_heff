(* int64-bits: xorshift64 stream, SWAR popcount and bit reversal by hand,
   STEPS values; Int64 as unsigned (logical shifts, printed with %Lu). *)
let steps = 125_000_000

let ( ^^ ) = Int64.logxor
let ( &&& ) = Int64.logand
let ( ||| ) = Int64.logor
let ( << ) = Int64.shift_left
let ( >>> ) = Int64.shift_right_logical

let[@inline] xorshift x =
  let x = x ^^ (x << 13) in
  let x = x ^^ (x >>> 7) in
  x ^^ (x << 17)

let[@inline] popcount x =
  let a = Int64.sub x ((x >>> 1) &&& 0x5555555555555555L) in
  let b = Int64.add (a &&& 0x3333333333333333L) ((a >>> 2) &&& 0x3333333333333333L) in
  let c = Int64.add b (b >>> 4) &&& 0x0F0F0F0F0F0F0F0FL in
  Int64.mul c 0x0101010101010101L >>> 56

let[@inline] reverse x =
  let x = ((x >>> 1) &&& 0x5555555555555555L) ||| ((x &&& 0x5555555555555555L) << 1) in
  let x = ((x >>> 2) &&& 0x3333333333333333L) ||| ((x &&& 0x3333333333333333L) << 2) in
  let x = ((x >>> 4) &&& 0x0F0F0F0F0F0F0F0FL) ||| ((x &&& 0x0F0F0F0F0F0F0F0FL) << 4) in
  let x = ((x >>> 8) &&& 0x00FF00FF00FF00FFL) ||| ((x &&& 0x00FF00FF00FF00FFL) << 8) in
  let x = ((x >>> 16) &&& 0x0000FFFF0000FFFFL) ||| ((x &&& 0x0000FFFF0000FFFFL) << 16) in
  (x >>> 32) ||| (x << 32)

let rec loop n x pop h =
  if n = 0 then Printf.printf "%Lu %Lu\n" pop h
  else
    let y = xorshift x in
    loop (n - 1) y (Int64.add pop (popcount y)) (Int64.mul h 31L ^^ reverse y)

let () = loop steps 88172645463325252L 0L 0L
