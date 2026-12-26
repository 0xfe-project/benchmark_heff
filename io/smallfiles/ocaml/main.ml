(* smallfiles: N small files made in DIR (file i: "file i\n", i % 50 + 1
   times), the directory listed (sorted), each read back, each removed,
   and DIR removed.  `main DIR N`. *)
let () =
  if Array.length Sys.argv < 3 then (print_endline "main DIR N"; exit 1);
  let dir = Sys.argv.(1) and n = int_of_string Sys.argv.(2) in
  (try Sys.mkdir dir 0o777 with Sys_error _ -> ());
  let written = ref 0 in
  for i = 0 to n - 1 do
    let piece = Printf.sprintf "file %d\n" i in
    let content = String.concat "" (List.init (i mod 50 + 1) (fun _ -> piece)) in
    try
      Out_channel.with_open_bin (Filename.concat dir (Printf.sprintf "f%d.txt" i))
        (fun oc -> Out_channel.output_string oc content);
      incr written
    with Sys_error _ -> ()
  done;
  let names = Sys.readdir dir in
  Array.sort compare names;
  let bytes = ref 0 in
  Array.iter (fun name ->
      try
        bytes := !bytes + String.length (In_channel.with_open_bin (Filename.concat dir name) In_channel.input_all)
      with Sys_error _ -> ()) names;
  let removed = ref 0 in
  Array.iter (fun name ->
      try Sys.remove (Filename.concat dir name); incr removed with Sys_error _ -> ()) names;
  (try Sys.rmdir dir with Sys_error _ -> ());
  Printf.printf "files %d listed %d bytes %d removed %d\n" !written (Array.length names) !bytes !removed
