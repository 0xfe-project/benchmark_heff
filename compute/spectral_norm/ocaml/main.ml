(* spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
   of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
   each sum over j in order; prints round(sqrt(u.v / v.v) * 1e9). *)
let n = 2500

let a i j = 1.0 /. float_of_int (((i + j) * (i + j + 1) / 2) + i + 1)

let av v out =
  for i = 0 to n - 1 do
    let s = ref 0.0 in
    for j = 0 to n - 1 do s := !s +. (a i j *. v.(j)) done;
    out.(i) <- !s
  done

let atv v out =
  for i = 0 to n - 1 do
    let s = ref 0.0 in
    for j = 0 to n - 1 do s := !s +. (a j i *. v.(j)) done;
    out.(i) <- !s
  done

let atav v out tmp = av v tmp; atv tmp out

let () =
  let u = Array.make n 1.0 and v = Array.make n 0.0 and t = Array.make n 0.0 in
  for _ = 1 to 10 do atav u v t; atav v u t done;
  let vbv = ref 0.0 and vv = ref 0.0 in
  for i = 0 to n - 1 do
    vbv := !vbv +. (u.(i) *. v.(i));
    vv := !vv +. (v.(i) *. v.(i))
  done;
  Printf.printf "%d\n" (int_of_float (Float.floor ((sqrt (!vbv /. !vv) *. 1000000000.0) +. 0.5)))
