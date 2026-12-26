(* quicksort: N Ints (x = x * 48271 mod 2147483647 from 5, each x mod 1e9)
   sorted in place by a hand-written quicksort: median of three, Hoare
   partition, insertion sort below 16 elements.  Then the first, median and
   last, the number of distinct values and the sum of (i + 1) * a.(i) mod
   1e9+7.  An int array (the functions annotated so, as `<` on ints is
   then a machine comparison, not the polymorphic compare), refs and while
   loops. *)
let n = 5000000
let p = 1000000007

let insertion (a : int array) lo hi =
  for k = lo + 1 to hi do
    let v = a.(k) in
    let m = ref (k - 1) in
    while !m >= lo && a.(!m) > v do
      a.(!m + 1) <- a.(!m);
      decr m
    done;
    a.(!m + 1) <- v
  done

let swap (a : int array) i j =
  let t = a.(i) in
  a.(i) <- a.(j);
  a.(j) <- t

let rec quicksort (a : int array) lo hi =
  if hi - lo < 16 then insertion a lo hi
  else begin
    let mid = lo + (hi - lo) / 2 in
    if a.(mid) < a.(lo) then swap a lo mid;
    if a.(hi) < a.(lo) then swap a lo hi;
    if a.(hi) < a.(mid) then swap a mid hi;
    let pivot = a.(mid) in
    let i = ref (lo - 1) and j = ref (hi + 1) in
    let continue = ref true in
    while !continue do
      incr i;
      while a.(!i) < pivot do incr i done;
      decr j;
      while a.(!j) > pivot do decr j done;
      if !i >= !j then continue := false else swap a !i !j
    done;
    quicksort a lo !j;
    quicksort a (!j + 1) hi
  end

let () =
  let x = ref 5 in
  let a = Array.init n (fun _ -> x := !x * 48271 mod 2147483647; !x mod 1000000000) in
  quicksort a 0 (n - 1);
  let distinct = ref 1 and check = ref 0 in
  Array.iteri (fun i v ->
    if i > 0 && v <> a.(i - 1) then incr distinct;
    check := (!check + (i + 1) * v) mod p) a;
  Printf.printf "n %d\nfirst %d\nmedian %d\nlast %d\ndistinct %d\ncheck %d\n" n a.(0) a.(n / 2) a.(n - 1) !distinct !check
