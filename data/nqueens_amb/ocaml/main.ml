(* nqueens_amb: the N queens' solutions counted.  OCaml 5's continuations
   are one-shot, so this is the direct version of the amb (pick/fail)
   program: for each column, each row 1..N in order is picked and checked
   against the queens placed so far (a list, the latest first); a solution
   counts 1, a failed check 0. *)
let n = 13

let rec safe queen diag = function
  | [] -> true
  | q :: qs -> queen <> q && queen <> q + diag && queen <> q - diag && safe queen (diag + 1) qs

let rec place size column rest =
  if column = 0 then 1
  else begin
    let acc = ref 0 in
    for i = 1 to size do
      if safe i 1 rest then acc := !acc + place size (column - 1) (i :: rest)
    done;
    !acc
  end

let () = Printf.printf "%d\n" (place n n [])
