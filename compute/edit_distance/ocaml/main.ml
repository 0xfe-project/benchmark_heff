(* edit_distance: the Levenshtein distance of two strings of L letters of
   "acgt" (each letter x mod 4 of a MINSTD stream, x = x * 48271 mod
   2147483647, from 1 and from 2), by the dynamic programming table kept as
   two rows. *)
let l = 15000

let letters x0 =
  let x = ref x0 in
  String.init l (fun _ -> x := !x * 48271 mod 2147483647; "acgt".[!x mod 4])

let () =
  let s = letters 1 and t = letters 2 in
  let prev = ref (Array.init (l + 1) (fun j -> j)) and cur = ref (Array.make (l + 1) 0) in
  for i = 1 to l do
    let p = !prev and c = !cur in
    c.(0) <- i;
    for j = 1 to l do
      let d = p.(j - 1) + (if s.[i - 1] <> t.[j - 1] then 1 else 0) in
      c.(j) <- min d (min (p.(j) + 1) (c.(j - 1) + 1))
    done;
    prev := c;
    cur := p
  done;
  Printf.printf "distance %d\n" !prev.(l)
