(* matmul: C = A x B, N x N matrices of floats, the naive O(N^3) product
   (loops i, k, j over arrays of rows).  A(i,j) = (3i + 5j) mod 17 - 8,
   B(i,j) = (7i + 2j) mod 13 - 6: small integers, so every sum is exact.
   Prints the sum of C and C(N/2, N/3). *)
let n = 1000

let () =
  let a = Array.init n (fun i -> Array.init n (fun j -> float_of_int (((3 * i) + (5 * j)) mod 17 - 8))) in
  let b = Array.init n (fun i -> Array.init n (fun j -> float_of_int (((7 * i) + (2 * j)) mod 13 - 6))) in
  let c = Array.init n (fun _ -> Array.make n 0.0) in
  for i = 0 to n - 1 do
    let ci = c.(i) and ai = a.(i) in
    for k = 0 to n - 1 do
      let aik = ai.(k) and bk = b.(k) in
      for j = 0 to n - 1 do ci.(j) <- ci.(j) +. (aik *. bk.(j)) done
    done
  done;
  let sum = Array.fold_left (Array.fold_left ( +. )) 0.0 c in
  Printf.printf "sum %d center %d\n" (int_of_float sum) (int_of_float c.(n / 2).(n / 3))
