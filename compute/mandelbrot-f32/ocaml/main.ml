(* mandelbrot-f32: mandelbrot's escape times in single precision over a
   SIZE x SIZE grid of [-1.5, 0.5] x [-1, 1], at most MAXITER iterations;
   prints the sum of the iteration counts.  OCaml has no single-precision
   arithmetic: each operation is done on float (double) and rounded to
   single precision (stored to a float32 Bigarray cell and read back,
   which ocamlopt compiles inline to fcvt instructions), which for +, -, *,
   / gives exactly the single-precision result, as JavaScript's Math.fround
   does. *)
let size = 1600
let max_iter = 200

let cell : (float, Bigarray.float32_elt, Bigarray.c_layout) Bigarray.Array1.t =
  Bigarray.Array1.create Bigarray.float32 Bigarray.c_layout 1

let[@inline] r x = Bigarray.Array1.unsafe_set cell 0 x; Bigarray.Array1.unsafe_get cell 0
let[@inline] ( +: ) a b = r (a +. b)
let[@inline] ( -: ) a b = r (a -. b)
let[@inline] ( *: ) a b = r (a *. b)
let[@inline] ( /: ) a b = r (a /. b)

let escape cr ci =
  let zr = ref 0.0 and zi = ref 0.0 and tr = ref 0.0 and ti = ref 0.0 in
  let i = ref 0 in
  while !i < max_iter && !tr +: !ti <= 4.0 do
    zi := ((2.0 *: !zr) *: !zi) +: ci;
    zr := (!tr -: !ti) +: cr;
    tr := !zr *: !zr;
    ti := !zi *: !zi;
    incr i
  done;
  !i

let coord k off = ((2.0 *: r (float_of_int k)) /: r (float_of_int size)) -: off

let () =
  let acc = ref 0 in
  for y = 0 to size - 1 do
    let ci = coord y 1.0 in
    for x = 0 to size - 1 do
      acc := !acc + escape (coord x 1.5) ci
    done
  done;
  Printf.printf "%d\n" !acc
