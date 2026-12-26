(* primes: the primes below N counted by a sieve of Eratosthenes over a
   byte for each number (1, perhaps prime): for each p from 2 while
   p * p < N whose byte is still 1, its multiples from p * p crossed off;
   then the bytes from 2 on counted. *)
let limit = 5_000_000

let () =
  let sieve = Bytes.make limit '\001' in
  let p = ref 2 in
  while !p * !p < limit do
    if Bytes.get sieve !p = '\001' then begin
      let j = ref (!p * !p) in
      while !j < limit do
        Bytes.set sieve !j '\000';
        j := !j + !p
      done
    end;
    incr p
  done;
  let acc = ref 0 in
  for i = 2 to limit - 1 do
    acc := !acc + Char.code (Bytes.get sieve i)
  done;
  Printf.printf "%d\n" !acc
