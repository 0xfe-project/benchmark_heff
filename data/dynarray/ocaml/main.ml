(* dynarray: the standard library's Dynarray (OCaml 5.2+), grown by
   add_last (no presizing), popped by pop_last. *)
let n = 20000000

let () =
  let a = Dynarray.create () in
  for i = 0 to n - 1 do
    Dynarray.add_last a (i * 2654435761 mod 1000003)
  done;
  for i = 1 to Dynarray.length a - 1 do
    Dynarray.set a i ((Dynarray.get a i + Dynarray.get a (i - 1)) mod 1000003)
  done;
  let x = ref 7 and reads = ref 0 in
  for _ = 0 to n - 1 do
    x := !x * 48271 mod 2147483647;
    reads := !reads + Dynarray.get a (!x mod Dynarray.length a)
  done;
  let popped = ref 0 in
  while Dynarray.length a > n / 2 do
    popped := !popped + Dynarray.pop_last a
  done;
  Printf.printf "len %d\nreads %d\npopped %d\nlast %d\n" (Dynarray.length a) !reads
    !popped (Dynarray.get_last a)
