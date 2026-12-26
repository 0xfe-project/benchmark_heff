(* queens: the N queens' solutions counted by backtracking, the queens placed
   so far a list (the latest first), each column of a row checked against
   all of them. *)
let n = 13

let rec safe c d = function
  | [] -> true
  | q :: qs -> c <> q && c - q <> d && q - c <> d && safe c (d + 1) qs

let rec place size row qs =
  if row = size then 1
  else begin
    let acc = ref 0 in
    for c = 0 to size - 1 do
      if safe c 1 qs then acc := !acc + place size (row + 1) (c :: qs)
    done;
    !acc
  end

let () = Printf.printf "%d\n" (place n 0 [])
