(* fib: the doubly recursive Fibonacci, fib N. *)
let n = 40

let rec fib k = if k < 2 then k else fib (k - 1) + fib (k - 2)

let () = Printf.printf "%d\n" (fib n)
