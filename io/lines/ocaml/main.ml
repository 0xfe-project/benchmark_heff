(* lines: wc and grep at once, a line at a time (In_channel.input_line):
   each line's words (runs of bytes other than space and tab), and
   whether "heff" is in it. *)
let has_heff l =
  let n = String.length l in
  let rec go i =
    i + 4 <= n
    && ((String.unsafe_get l i = 'h' && String.unsafe_get l (i + 1) = 'e'
         && String.unsafe_get l (i + 2) = 'f' && String.unsafe_get l (i + 3) = 'f')
        || go (i + 1))
  in
  go 0

let () =
  if Array.length Sys.argv < 2 then (print_endline "main FILE"; exit 1);
  let ic = open_in_bin Sys.argv.(1) in
  let lines = ref 0 and words = ref 0 and matches = ref 0 in
  (try
     while true do
       let l = input_line ic in
       incr lines;
       let inw = ref false in
       String.iter (fun c -> if c = ' ' || c = '\t' then inw := false
                             else (if not !inw then incr words; inw := true)) l;
       if has_heff l then incr matches
     done
   with End_of_file -> ());
  let bytes = pos_in ic in
  close_in ic;
  Printf.printf "lines %d words %d bytes %d match %d\n" !lines !words bytes !matches
