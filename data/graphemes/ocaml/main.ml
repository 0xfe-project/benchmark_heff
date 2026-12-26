(* graphemes: input.txt split into lines and words (String.split_on_char),
   each word into grapheme clusters by decoding it with
   String.get_utf_8_uchar and the restricted rule (the stdlib has no UAX #29
   segmentation); clusters counted in a Hashtbl keyed by the cluster's
   string (String.sub); each word reversed by clusters into a Buffer, the
   reversed text hashed scalar by scalar: h = (h * 31 + cp) mod 1000000007. *)

let p = 1000000007

let extends c =
  (c >= 0x300 && c <= 0x36F) || c = 0xFE0F || c = 0x20E3
  || (c >= 0x1F3FB && c <= 0x1F3FF) || c = 0x200D

let regional c = c >= 0x1F1E6 && c <= 0x1F1FF

(* the word's grapheme clusters and its number of scalars *)
let clusters word =
  let n = String.length word in
  let rec go i start prev lone acc scalars =
    if i >= n then (List.rev (String.sub word start (i - start) :: acc), scalars)
    else
      let d = String.get_utf_8_uchar word i in
      let c = Uchar.to_int (Uchar.utf_decode_uchar d) in
      let i' = i + Uchar.utf_decode_length d in
      if i > 0 && (extends c || prev = 0x200D || (regional c && lone)) then
        go i' start c false acc (scalars + 1)
      else
        let acc = if i > 0 then String.sub word start (i - start) :: acc else acc in
        go i' i c (regional c) acc (scalars + 1)
  in
  if n = 0 then ([], 0) else go 0 0 0 false [] 0

let () =
  let text = In_channel.with_open_bin "input.txt" In_channel.input_all in
  let counts = Hashtbl.create 1024 in
  let reversed = Buffer.create (String.length text) in
  let lines = ref 0 and words = ref 0 and graphemes = ref 0 and scalars = ref 0 in
  let ls = List.filter (fun l -> l <> "") (String.split_on_char '\n' text) in
  List.iter
    (fun line ->
      incr lines;
      List.iteri
        (fun j word ->
          incr words;
          let g, s = clusters word in
          graphemes := !graphemes + List.length g;
          scalars := !scalars + s;
          List.iter
            (fun c ->
              match Hashtbl.find_opt counts c with
              | Some k -> Hashtbl.replace counts c (k + 1)
              | None -> Hashtbl.add counts c 1)
            g;
          if j > 0 then Buffer.add_char reversed ' ';
          List.iter (Buffer.add_string reversed) (List.rev g))
        (String.split_on_char ' ' line);
      Buffer.add_char reversed '\n')
    ls;
  let r = Buffer.contents reversed in
  let rec hash i h =
    if i >= String.length r then h
    else
      let d = String.get_utf_8_uchar r i in
      hash (i + Uchar.utf_decode_length d)
        ((h * 31 + Uchar.to_int (Uchar.utf_decode_uchar d)) mod p)
  in
  let h = hash 0 0 in
  let best = Hashtbl.fold (fun _ v m -> max v m) counts 0 in
  Printf.printf "lines %d\nwords %d\ngraphemes %d\nscalars %d\ndistinct %d\nmaxcount %d\nhash %d\n"
    !lines !words !graphemes !scalars (Hashtbl.length counts) best h
