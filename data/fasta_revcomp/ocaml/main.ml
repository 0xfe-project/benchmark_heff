(* fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
   ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
   against cumulative probabilities, lines of 60, into a Buffer), then its
   reverse-complement (each record's sequence reversed and complemented,
   lines of 60); prints each text's length and Adler-32 (written here: the
   standard library has none). *)
let n = 1000000

let alu =
  "GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA"

let iub =
  [| ('a', 0.27); ('c', 0.12); ('g', 0.12); ('t', 0.27); ('B', 0.02); ('D', 0.02); ('H', 0.02); ('K', 0.02);
     ('M', 0.02); ('N', 0.02); ('R', 0.02); ('S', 0.02); ('V', 0.02); ('W', 0.02); ('Y', 0.02) |]

let homo = [| ('a', 0.3029549426680); ('c', 0.1979883004921); ('g', 0.1975473066391); ('t', 0.3015094502008) |]

let last = ref 42

let random () =
  last := ((!last * 3877) + 29573) mod 139968;
  float_of_int !last /. 139968.0

let repeat b header src count =
  Buffer.add_string b header;
  let len = String.length src and i = ref 0 in
  while !i < count do
    let k = min 60 (count - !i) in
    for j = !i to !i + k - 1 do Buffer.add_char b src.[j mod len] done;
    Buffer.add_char b '\n';
    i := !i + k
  done

let randomly b header table count =
  Buffer.add_string b header;
  let nt = Array.length table and p = ref 0.0 in
  let cum = Array.map (fun (_, q) -> p := !p +. q; !p) table in
  let i = ref 0 in
  while !i < count do
    let k = min 60 (count - !i) in
    for _ = 1 to k do
      let r = random () in
      let j = ref 0 in
      while !j < nt - 1 && not (r < cum.(!j)) do incr j done;
      Buffer.add_char b (fst table.(!j))
    done;
    Buffer.add_char b '\n';
    i := !i + k
  done

let adler32 s =
  let a = ref 1 and b = ref 0 in
  String.iter (fun c -> a := (!a + Char.code c) mod 65521; b := (!b + !a) mod 65521) s;
  (!b lsl 16) lor !a

let revcomp s =
  let comp = Bytes.init 256 Char.chr in
  String.iteri (fun i c -> Bytes.set comp (Char.code c) "TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR".[i]) "ACBDGHKMNSRUTWVYacbdghkmnsrutwvy";
  let n = String.length s and o = Buffer.create (String.length s) and seq = Buffer.create (1 lsl 20) in
  let i = ref 0 in
  while !i < n do
    let e = String.index_from s !i '\n' in
    Buffer.add_string o (String.sub s !i (e - !i + 1));
    i := e + 1;
    Buffer.clear seq;
    while !i < n && s.[!i] <> '>' do
      let e = String.index_from s !i '\n' in
      Buffer.add_substring seq s !i (e - !i);
      i := e + 1
    done;
    let k = ref (Buffer.length seq) in
    while !k > 0 do
      let m = min 60 !k in
      for _ = 1 to m do
        decr k;
        Buffer.add_char o (Bytes.get comp (Char.code (Buffer.nth seq !k)))
      done;
      Buffer.add_char o '\n'
    done
  done;
  Buffer.contents o

let () =
  let b = Buffer.create (1 lsl 20) in
  repeat b ">ONE Homo sapiens alu\n" alu (2 * n);
  randomly b ">TWO IUB ambiguity codes\n" iub (3 * n);
  randomly b ">THREE Homo sapiens frequency\n" homo (5 * n);
  let f = Buffer.contents b in
  let r = revcomp f in
  Printf.printf "fasta %d %d\nrevcomp %d %d\n" (String.length f) (adler32 f) (String.length r) (adler32 r)
