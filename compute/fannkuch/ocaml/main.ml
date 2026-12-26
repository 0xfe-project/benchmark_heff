(* fannkuch: the benchmarks game's fannkuch-redux, sequential: every
   permutation of 0..N-1 (in the game's order), each one's flips counted;
   the checksum (flips added for even permutations, subtracted for odd) and
   the most flips. *)
let n = 10

let () =
  let perm1 = Array.init n (fun i -> i) and count = Array.make n 0 in
  let maxflips = ref 0 and checksum = ref 0 and permcount = ref 0 and r = ref n in
  try
    while true do
      while !r <> 1 do
        count.(!r - 1) <- !r;
        decr r
      done;
      let perm = Array.copy perm1 in
      let flips = ref 0 in
      while perm.(0) <> 0 do
        let i = ref 0 and j = ref perm.(0) in
        while !i < !j do
          let t = perm.(!i) in
          perm.(!i) <- perm.(!j);
          perm.(!j) <- t;
          incr i;
          decr j
        done;
        incr flips
      done;
      if !flips > !maxflips then maxflips := !flips;
      checksum := !checksum + (if !permcount mod 2 = 0 then !flips else - !flips);
      let continue = ref true in
      while !continue do
        if !r = n then begin
          Printf.printf "%d\nPfannkuchen(%d) = %d\n" !checksum n !maxflips;
          raise Exit
        end;
        let perm0 = perm1.(0) in
        Array.blit perm1 1 perm1 0 !r;
        perm1.(!r) <- perm0;
        count.(!r) <- count.(!r) - 1;
        if count.(!r) > 0 then continue := false else incr r
      done;
      incr permcount
    done
  with Exit -> ()
