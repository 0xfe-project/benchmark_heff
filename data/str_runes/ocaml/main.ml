(* str_runes: String.get_utf_8_uchar over the input, PASSES times. *)
let passes = 8

let () =
  let s = In_channel.with_open_bin "input.txt" In_channel.input_all in
  let len = String.length s in
  let n = ref 0 and k = ref 0 and sum = ref 0 in
  for _ = 1 to passes do
    let i = ref 0 in
    while !i < len do
      let d = String.get_utf_8_uchar s !i in
      let c = Uchar.to_int (Uchar.utf_decode_uchar d) in
      incr n;
      if c >= 128 then begin incr k; sum := !sum + c end;
      i := !i + Uchar.utf_decode_length d
    done
  done;
  Printf.printf "runes %d\nnonascii %d\ncpsum %d\n" !n !k !sum
