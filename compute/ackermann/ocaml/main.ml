(* ackermann: Ackermann's function A(3, 10) by its plain recursion (deep:
   some 8000 frames, 44M calls). *)
let rec ack m n = if m = 0 then n + 1 else if n = 0 then ack (m - 1) 1 else ack (m - 1) (ack m (n - 1))

let () = Printf.printf "ack(3,10) = %d\n" (ack 3 10)
