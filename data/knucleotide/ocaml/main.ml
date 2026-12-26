(* knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
   the >THREE sequence (upper-cased) and its k-mers counted in a Hashtbl
   (each a String.sub) for k = 1, 2, 3, 4, 6, 12, 18; prints the 1-mers and
   2-mers by count (then by name) and the counts of five sequences.
   (Counts, not the game's percentages: no float to round.) *)
let count seq k =
  let t = Hashtbl.create 1024 in
  for i = 0 to String.length seq - k do
    let w = String.sub seq i k in
    match Hashtbl.find_opt t w with
    | Some r -> incr r
    | None -> Hashtbl.add t w (ref 1)
  done;
  t

let () =
  let text = try In_channel.with_open_bin "input.txt" In_channel.input_all with Sys_error _ -> print_endline "no input.txt"; exit 1 in
  let rec find i = if String.sub text i 6 = ">THREE" then i else find (i + 1) in
  let start = String.index_from text (find 0) '\n' + 1 in
  let stop = try String.index_from text start '>' with Not_found -> String.length text in
  let b = Buffer.create (stop - start) in
  for i = start to stop - 1 do if text.[i] <> '\n' then Buffer.add_char b (Char.uppercase_ascii text.[i]) done;
  let seq = Buffer.contents b in
  for k = 1 to 2 do
    Hashtbl.fold (fun name c acc -> (name, !c) :: acc) (count seq k) []
    |> List.sort (fun (a, x) (b, y) -> if x <> y then compare y x else compare a b)
    |> List.iter (fun (name, c) -> Printf.printf "%s %d\n" name c);
    print_newline ()
  done;
  List.iter
    (fun s ->
      let c = match Hashtbl.find_opt (count seq (String.length s)) s with Some r -> !r | None -> 0 in
      Printf.printf "%d\t%s\n" c s)
    [ "GGT"; "GGTA"; "GGTATT"; "GGTATTTTAATT"; "GGTATTTTAATTTATAGT" ]
