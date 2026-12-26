(* bigrams: the text split into lines and each line into words at ' '
   (String.split_on_char); each word and each pair of consecutive words on a
   line (a key w1 ^ " " ^ w2) counted in a Hashtbl; the bigram keys sorted
   with List.sort compare. *)
let p = 1000000007

let bump t k =
  match Hashtbl.find_opt t k with
  | Some r -> incr r
  | None -> Hashtbl.add t k (ref 1)

(* the most frequent key, the smallest of those tied *)
let top t =
  Hashtbl.fold
    (fun k r (bk, bn) -> if !r > bn || (!r = bn && k < bk) then (k, !r) else (bk, bn))
    t ("", 0)

let () =
  let text = In_channel.with_open_bin "input.txt" In_channel.input_all in
  let counts1 = Hashtbl.create 4096 and counts2 = Hashtbl.create 4096 in
  let words = ref 0 and bigrams = ref 0 in
  List.iter
    (fun line ->
      if line <> "" then begin
        let ws = String.split_on_char ' ' line in
        let rec go = function
          | a :: (b :: _ as rest) ->
              bump counts2 (a ^ " " ^ b);
              incr bigrams;
              go rest
          | _ -> ()
        in
        List.iter (fun w -> bump counts1 w; incr words) ws;
        go ws
      end)
    (String.split_on_char '\n' text);
  let keys = List.sort compare (Hashtbl.fold (fun k _ acc -> k :: acc) counts2 []) in
  let _, check =
    List.fold_left
      (fun (r, sum) k -> (r + 1, (sum + (r + 1) * !(Hashtbl.find counts2 k)) mod p))
      (0, 0) keys
  in
  let tw, tn = top counts1 and tb, tbn = top counts2 in
  Printf.printf "words %d\nbigrams %d\ndistinct_words %d\ndistinct_bigrams %d\n" !words !bigrams
    (Hashtbl.length counts1) (Hashtbl.length counts2);
  Printf.printf "top_word %s %d\ntop_bigram %s %d\ncheck %d\n" tw tn tb tbn check
