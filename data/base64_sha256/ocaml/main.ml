(* base64_sha256: input.bin (32 MiB) encoded to Base64 (standard alphabet,
   padded) and decoded back, the round trip compared, and the SHA-256 of
   the bytes and of their Base64 -- both written here (the standard library
   has neither; Digest is MD5).  32-bit words are native ints, masked. *)
let b64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

let encode s =
  let n = String.length s in
  let o = Bytes.create ((n + 2) / 3 * 4) in
  let j = ref 0 in
  let put c = Bytes.unsafe_set o !j c; incr j in
  let i = ref 0 in
  while !i + 3 <= n do
    let v = (Char.code s.[!i] lsl 16) lor (Char.code s.[!i + 1] lsl 8) lor Char.code s.[!i + 2] in
    put b64.[v lsr 18]; put b64.[(v lsr 12) land 63]; put b64.[(v lsr 6) land 63]; put b64.[v land 63];
    i := !i + 3
  done;
  (match n - !i with
   | 1 -> let v = Char.code s.[!i] lsl 16 in put b64.[v lsr 18]; put b64.[(v lsr 12) land 63]; put '='; put '='
   | 2 ->
       let v = (Char.code s.[!i] lsl 16) lor (Char.code s.[!i + 1] lsl 8) in
       put b64.[v lsr 18]; put b64.[(v lsr 12) land 63]; put b64.[(v lsr 6) land 63]; put '='
   | _ -> ());
  Bytes.unsafe_to_string o

let decode s =
  let value = Array.make 256 0 in
  String.iteri (fun i c -> value.(Char.code c) <- i) b64;
  let n = String.length s in
  let o = Buffer.create (n / 4 * 3) in
  let i = ref 0 in
  while !i < n do
    let v k = value.(Char.code s.[!i + k]) in
    let x = (v 0 lsl 18) lor (v 1 lsl 12) lor (v 2 lsl 6) lor v 3 in
    Buffer.add_char o (Char.chr (x lsr 16));
    if s.[!i + 2] <> '=' then Buffer.add_char o (Char.chr ((x lsr 8) land 255));
    if s.[!i + 3] <> '=' then Buffer.add_char o (Char.chr (x land 255));
    i := !i + 4
  done;
  Buffer.contents o

let k =
  [| 0x428a2f98; 0x71374491; 0xb5c0fbcf; 0xe9b5dba5; 0x3956c25b; 0x59f111f1; 0x923f82a4; 0xab1c5ed5; 0xd807aa98; 0x12835b01;
     0x243185be; 0x550c7dc3; 0x72be5d74; 0x80deb1fe; 0x9bdc06a7; 0xc19bf174; 0xe49b69c1; 0xefbe4786; 0x0fc19dc6; 0x240ca1cc;
     0x2de92c6f; 0x4a7484aa; 0x5cb0a9dc; 0x76f988da; 0x983e5152; 0xa831c66d; 0xb00327c8; 0xbf597fc7; 0xc6e00bf3; 0xd5a79147;
     0x06ca6351; 0x14292967; 0x27b70a85; 0x2e1b2138; 0x4d2c6dfc; 0x53380d13; 0x650a7354; 0x766a0abb; 0x81c2c92e; 0x92722c85;
     0xa2bfe8a1; 0xa81a664b; 0xc24b8b70; 0xc76c51a3; 0xd192e819; 0xd6990624; 0xf40e3585; 0x106aa070; 0x19a4c116; 0x1e376c08;
     0x2748774c; 0x34b0bcb5; 0x391c0cb3; 0x4ed8aa4a; 0x5b9cca4f; 0x682e6ff3; 0x748f82ee; 0x78a5636f; 0x84c87814; 0x8cc70208;
     0x90befffa; 0xa4506ceb; 0xbef9a3f7; 0xc67178f2 |]

let mask = 0xFFFFFFFF
let rotr x n = ((x lsr n) lor (x lsl (32 - n))) land mask

let block h p off =
  let w = Array.make 64 0 in
  for i = 0 to 15 do
    let b j = Char.code (Bytes.unsafe_get p (off + (4 * i) + j)) in
    w.(i) <- (b 0 lsl 24) lor (b 1 lsl 16) lor (b 2 lsl 8) lor b 3
  done;
  for i = 16 to 63 do
    let s0 = rotr w.(i - 15) 7 lxor rotr w.(i - 15) 18 lxor (w.(i - 15) lsr 3) in
    let s1 = rotr w.(i - 2) 17 lxor rotr w.(i - 2) 19 lxor (w.(i - 2) lsr 10) in
    w.(i) <- (w.(i - 16) + s0 + w.(i - 7) + s1) land mask
  done;
  let a = ref h.(0) and b = ref h.(1) and c = ref h.(2) and d = ref h.(3) in
  let e = ref h.(4) and f = ref h.(5) and g = ref h.(6) and hh = ref h.(7) in
  for i = 0 to 63 do
    let t1 = (!hh + (rotr !e 6 lxor rotr !e 11 lxor rotr !e 25) + ((!e land !f) lxor (lnot !e land mask land !g)) + k.(i) + w.(i)) land mask in
    let t2 = ((rotr !a 2 lxor rotr !a 13 lxor rotr !a 22) + ((!a land !b) lxor (!a land !c) lxor (!b land !c))) land mask in
    hh := !g; g := !f; f := !e; e := (!d + t1) land mask; d := !c; c := !b; b := !a; a := (t1 + t2) land mask
  done;
  List.iteri (fun i x -> h.(i) <- (h.(i) + x) land mask) [ !a; !b; !c; !d; !e; !f; !g; !hh ]

let sha256 s =
  let h = [| 0x6a09e667; 0xbb67ae85; 0x3c6ef372; 0xa54ff53a; 0x510e527f; 0x9b05688c; 0x1f83d9ab; 0x5be0cd19 |] in
  let n = String.length s in
  let full = n / 64 * 64 in
  let b = Bytes.unsafe_of_string s in
  let i = ref 0 in
  while !i < full do block h b !i; i := !i + 64 done;
  let r = n - full in
  let total = if r + 9 <= 64 then 64 else 128 in
  let last = Bytes.make total '\000' in
  Bytes.blit_string s full last 0 r;
  Bytes.set last r '\x80';
  let bits = n * 8 in
  for j = 0 to 7 do Bytes.set last (total - 1 - j) (Char.chr ((bits lsr (8 * j)) land 255)) done;
  block h last 0;
  if total = 128 then block h last 64;
  String.concat "" (Array.to_list (Array.map (Printf.sprintf "%08x") h))

let () =
  let s = try In_channel.with_open_bin "input.bin" In_channel.input_all with Sys_error _ -> print_endline "no input.bin"; exit 1 in
  let e = encode s in
  let d = decode e in
  Printf.printf "encoded %d\nroundtrip %s\nsha256 %s\nsha256 of base64 %s\n" (String.length e) (if d = s then "ok" else "differs") (sha256 s) (sha256 e)
