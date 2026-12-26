(* pipe: stdin to stdout, a line at a time (input_line, a buffered
   channel): each line as "N\tLINE\n", N its number from 1, LINE with a-z
   made A-Z. *)
let () =
  set_binary_mode_in stdin true;
  set_binary_mode_out stdout true;
  let no = ref 0 in
  (try
     while true do
       let l = input_line stdin in
       incr no;
       print_string (string_of_int !no);
       print_char '\t';
       print_string (String.uppercase_ascii l);
       print_char '\n'
     done
   with End_of_file -> ());
  flush stdout
