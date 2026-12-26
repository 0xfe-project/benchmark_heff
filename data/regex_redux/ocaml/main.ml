(* regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
   headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
   matches counted, then the five IUB substitutions made one after another;
   prints the counts and the three lengths.  The Str library (OCaml's own,
   shipped with the compiler), whose alternation is written \| and whose |
   is a byte. *)
let variants =
  [ "agggtaaa|tttaccct"; "[cgt]gggtaaa|tttaccc[acg]"; "a[act]ggtaaa|tttacc[agt]t";
    "ag[act]gtaaa|tttac[agt]ct"; "agg[act]taaa|ttta[agt]cct"; "aggg[acg]aaa|ttt[cgt]ccct";
    "agggt[cgt]aa|tt[acg]accct"; "agggta[cgt]a|t[acg]taccct"; "agggtaa[cgt]|[acg]ttaccct" ]

let subst =
  [ ("tHa[Nt]", "<4>"); ("aND\\|caN\\|Ha[DS]\\|WaS", "<3>"); ("a[NSt]\\|BY", "<2>"); ("<[^>]*>", "|");
    ("|[^|][^|]*|", "-") ]

(* (a variant written as Str writes it: | between the alternatives) *)
let str_of v = String.concat "\\|" (String.split_on_char '|' v)

let count re s =
  let rec go at c =
    match Str.search_forward re s at with
    | exception Not_found -> c
    | _ -> go (Str.match_end ()) (c + 1)
  in
  go 0 0

let () =
  let text = try In_channel.with_open_bin "input.txt" In_channel.input_all with Sys_error _ -> print_endline "no input.txt"; exit 1 in
  let seq = Str.global_replace (Str.regexp ">[^\n]*\n\\|\n") "" text in
  List.iter (fun v -> Printf.printf "%s %d\n" v (count (Str.regexp (str_of v)) seq)) variants;
  let s = List.fold_left (fun s (p, r) -> Str.global_replace (Str.regexp p) r s) seq subst in
  Printf.printf "\n%d\n%d\n%d\n" (String.length text) (String.length seq) (String.length s)
