(* opt_floats: a float option and an (Int64, float) either, made and taken
   apart at once (Int64 and float boxed where the compiler keeps them). *)
type ('a, 'b) either = Left of 'a | Right of 'b

let steps = 50_000_000

let next x = Int64.add (Int64.mul x 6364136223846793005L) 1442695040888963407L

let ratio i = if i mod 7 = 0 then None else Some (float_of_int (i mod 1000) /. float_of_int (i mod 7))

let pick x i = if i mod 3 = 0 then Left x else Right (float_of_int (i mod 512) *. 0.25)

let or_zero = function None -> 0.0 | Some f -> f
let nothings n = function None -> n + 1 | Some _ -> n
let lefts acc = function Left n -> Int64.logxor acc n | Right _ -> acc
let rights acc = function Left _ -> acc | Right f -> acc +. f

let () =
  let rec loop i x ints floats noth =
    if i = steps then (ints, floats, noth)
    else
      let y = next x in
      let e = pick y i in
      let m = ratio i in
      loop (i + 1) y (lefts ints e) (rights (floats +. or_zero m) e) (nothings noth m)
  in
  let ints, floats, noth = loop 0 1L 0L 0.0 0 in
  Printf.printf "check %Ld %d %d\n" ints (int_of_float (Float.floor floats)) noth
