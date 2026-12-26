(* str_words: words split at ' ' and '\n', counted in a Hashtbl, keys sorted. *)
let () =
  let s = In_channel.with_open_bin "input.txt" In_channel.input_all in
  let len = String.length s in
  let counts = Hashtbl.create 4096 in
  let words = ref 0 and start = ref 0 in
  for i = 0 to len do
    if i = len || s.[i] = ' ' || s.[i] = '\n' then begin
      if !start < i then begin
        let w = String.sub s !start (i - !start) in
        (match Hashtbl.find_opt counts w with
         | Some r -> incr r
         | None -> Hashtbl.add counts w (ref 1));
        incr words
      end;
      start := i + 1
    end
  done;
  let keys = Hashtbl.fold (fun k v acc -> (k, !v) :: acc) counts [] in
  let keys = List.sort (fun (a, _) (b, _) -> String.compare a b) keys in
  let _, best, sum =
    List.fold_left
      (fun (j, best, sum) (_, c) -> (j + 1, max best c, (sum + (j + 1) * c) mod 1000000007))
      (0, 0, 0) keys
  in
  Printf.printf "words %d\ndistinct %d\nmax %d\ncheck %d\n" !words (List.length keys) best sum
