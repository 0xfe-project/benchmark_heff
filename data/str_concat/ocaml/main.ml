(* str_concat: a Buffer for s; fields by String.sub, consed (last first);
   t by String.concat. *)
let n = 10000000

let () =
  let b = Buffer.create 16 in
  for i = 0 to n - 1 do
    Buffer.add_string b (string_of_int (i * 7919 mod 1000003));
    Buffer.add_char b ','
  done;
  let s = Buffer.contents b in
  let len = String.length s in
  let fields = ref [] and h = ref 0 and start = ref 0 in
  for i = 0 to len - 1 do
    if s.[i] = ',' then begin
      let f = String.sub s !start (i - !start) in
      h := (!h * 31 + String.length f + Char.code f.[0]) mod 1000000007;
      fields := f :: !fields;
      start := i + 1
    end
  done;
  let t = String.concat ";" !fields in
  let sample = ref 0 and i = ref 0 in
  while !i < String.length t do
    sample := !sample + Char.code t.[!i];
    i := !i + 1000
  done;
  Printf.printf "len_s %d\nfields %d\nhash %d\nlen_t %d\nsample %d\n" len (List.length !fields) !h
    (String.length t) !sample
