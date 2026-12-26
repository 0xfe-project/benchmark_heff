(* mandelbrot: the escape time of each point of a SIZE x SIZE grid over
   [-1.5, 0.5] x [-1, 1], at most MAXITER iterations of z = z^2 + c while
   |z|^2 <= 4, on float; prints the sum of the iteration counts. *)
let size = 1600
let max_iter = 200

let escape cr ci =
  let zr = ref 0.0 and zi = ref 0.0 and tr = ref 0.0 and ti = ref 0.0 in
  let i = ref 0 in
  while !i < max_iter && !tr +. !ti <= 4.0 do
    zi := 2.0 *. !zr *. !zi +. ci;
    zr := !tr -. !ti +. cr;
    tr := !zr *. !zr;
    ti := !zi *. !zi;
    incr i
  done;
  !i

let () =
  let acc = ref 0 in
  for y = 0 to size - 1 do
    let ci = 2.0 *. float_of_int y /. float_of_int size -. 1.0 in
    for x = 0 to size - 1 do
      let cr = 2.0 *. float_of_int x /. float_of_int size -. 1.5 in
      acc := !acc + escape cr ci
    done
  done;
  Printf.printf "%d\n" !acc
