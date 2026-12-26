(* pidigits: the benchmarks game's pidigits, N = 5000 digits of pi by the
   unbounded spigot (Gibbons): acc, den and num big integers -- the
   standard library has none (Zarith is not part of it), so a small one is
   written here (arrays of 30-bit limbs, the few operations the spigot
   takes, acc's sign apart; the digit, below 10, found by subtracting den);
   ten digits a line, then a tab, ':' and how many so far. *)
let n = 5000
let bits = 30
let base = 1 lsl bits
let lmask = base - 1

(* a magnitude: limbs, little-endian, in a growable array; len its size *)
type big = { mutable d : int array; mutable len : int }

let small v = if v = 0 then { d = Array.make 8 0; len = 0 } else { d = Array.make 8 v; len = 1 }
let copy b = { d = Array.copy b.d; len = b.len }

let reserve a n = if n > Array.length a.d then begin
  let d = Array.make (2 * n) 0 in
  Array.blit a.d 0 d 0 a.len;
  a.d <- d
end

let trim a = while a.len > 0 && a.d.(a.len - 1) = 0 do a.len <- a.len - 1 done

let mul_small a m =
  if m = 0 then a.len <- 0
  else begin
    let carry = ref 0 in
    for i = 0 to a.len - 1 do
      let t = (a.d.(i) * m) + !carry in
      a.d.(i) <- t land lmask;
      carry := t lsr bits
    done;
    while !carry > 0 do
      reserve a (a.len + 1);
      a.d.(a.len) <- !carry land lmask;
      a.len <- a.len + 1;
      carry := !carry lsr bits
    done
  end

let add a b =
  let n = max a.len b.len in
  reserve a (n + 1);
  for i = a.len to n - 1 do a.d.(i) <- 0 done;
  let carry = ref 0 in
  for i = 0 to n - 1 do
    let t = a.d.(i) + (if i < b.len then b.d.(i) else 0) + !carry in
    a.d.(i) <- t land lmask;
    carry := t lsr bits
  done;
  a.len <- n;
  if !carry > 0 then (a.d.(n) <- !carry; a.len <- n + 1)

let sub a b =
  let borrow = ref 0 in
  for i = 0 to a.len - 1 do
    let t = a.d.(i) - (if i < b.len then b.d.(i) else 0) - !borrow in
    if t < 0 then (a.d.(i) <- t + base; borrow := 1) else (a.d.(i) <- t; borrow := 0)
  done;
  trim a

let cmp a b =
  if a.len <> b.len then compare a.len b.len
  else begin
    let i = ref (a.len - 1) in
    while !i >= 0 && a.d.(!i) = b.d.(!i) do decr i done;
    if !i < 0 then 0 else compare a.d.(!i) b.d.(!i)
  end

let () =
  (* acc goes below 0 after a digit is taken out: its sign kept apart *)
  let acc = small 0 and neg = ref false and den = small 1 and num = small 1 in
  let signed_add b =
    if not !neg then add acc b
    else if cmp acc b >= 0 then (sub acc b; if acc.len = 0 then neg := false)
    else begin let t = copy b in sub t acc; acc.d <- t.d; acc.len <- t.len; neg := false end
  in
  let signed_sub b =
    if !neg then add acc b
    else if cmp acc b >= 0 then sub acc b
    else begin let t = copy b in sub t acc; acc.d <- t.d; acc.len <- t.len; neg := true end
  in
  let k = ref 0 and i = ref 0 and line = Buffer.create 10 and out = Buffer.create 65536 in
  while !i < n do
    incr k;
    let k2 = (!k * 2) + 1 in
    let t = copy num in
    mul_small t 2;
    signed_add t;
    mul_small acc k2;
    mul_small den k2;
    mul_small num !k;
    if not (!neg || cmp num acc > 0) then begin
      let t = copy num in
      mul_small t 3;
      add t acc;
      let d = ref 0 in
      while cmp t den >= 0 do sub t den; incr d done;
      add t num;
      if cmp t den < 0 then begin
        Buffer.add_char line (Char.chr (48 + !d));
        incr i;
        if !i mod 10 = 0 || !i = n then begin
          Printf.bprintf out "%-10s\t:%d\n" (Buffer.contents line) !i;
          Buffer.clear line
        end;
        let u = copy den in
        mul_small u !d;
        signed_sub u;
        mul_small acc 10;
        mul_small num 10
      end
    end
  done;
  print_string (Buffer.contents out)
