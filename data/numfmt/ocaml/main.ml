(* numfmt: 1M integers and 1M floats formatted into one Buffer, each on a
   line (string_of_int, Printf.bprintf "%.6f"): the integers x - 1073741823,
   the floats ((x mod 2000001) - 1000000) / 64 with six decimals (each exact
   in binary and in six decimals, so no rounding is asked of any
   formatter), x drawn from MINSTD (x = x * 48271 mod 2147483647, from 42),
   an integer and then a float each step; prints the text's length and
   byte sum. *)
let n = 1000000

let () =
  let b = Buffer.create (1 lsl 20) and x = ref 42 in
  for _ = 1 to n do
    x := !x * 48271 mod 2147483647;
    Buffer.add_string b (string_of_int (!x - 1073741823));
    Buffer.add_char b '\n';
    x := !x * 48271 mod 2147483647;
    Printf.bprintf b "%.6f\n" (float_of_int ((!x mod 2000001) - 1000000) /. 64.0)
  done;
  let s = Buffer.contents b in
  let sum = ref 0 in
  String.iter (fun c -> sum := !sum + Char.code c) s;
  Printf.printf "numbers %d bytes %d sum %d\n" (2 * n) (String.length s) !sum
