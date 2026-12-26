(* bigfile: read IN whole, sum its bytes and count newlines, write it to
   OUT, read OUT back and compare, remove OUT. *)
let () =
  if Array.length Sys.argv < 3 then (print_endline "main IN OUT"; exit 1);
  let inp = Sys.argv.(1) and out = Sys.argv.(2) in
  let s = In_channel.with_open_bin inp In_channel.input_all in
  let n = String.length s in
  let sum = ref 0 and nl = ref 0 in
  for i = 0 to n - 1 do
    let b = Char.code (String.unsafe_get s i) in
    sum := !sum + b;
    if b = 10 then incr nl
  done;
  Out_channel.with_open_bin out (fun oc -> Out_channel.output_string oc s);
  let back = try Some (In_channel.with_open_bin out In_channel.input_all) with Sys_error _ -> None in
  Sys.remove out;
  Printf.printf "bytes %d lines %d sum %d copy %s\n" n !nl !sum
    (match back with None -> "unread" | Some b -> if String.equal b s then "ok" else "differs")
