(* json: input.json parsed into a tree (a hand-written recursive-descent
   parser: OCaml's standard library has no JSON), the tree walked (how many
   objects, arrays, numbers and their sum, strings and their bytes,
   booleans and nulls), then written back as minified JSON into a Buffer,
   whose length is printed. *)
type json =
  | Null
  | Bool of bool
  | Int of int
  | Float of float
  | Str of string
  | Arr of json list
  | Obj of (string * json) list

let parse s =
  let n = String.length s and i = ref 0 in
  let ws () = while !i < n && (match s.[!i] with ' ' | '\n' | '\t' | '\r' -> true | _ -> false) do incr i done in
  let expect c = if s.[!i] <> c then failwith (Printf.sprintf "expected %c at %d" c !i); incr i in
  let hex4 () = let v = int_of_string ("0x" ^ String.sub s !i 4) in i := !i + 4; v in
  let string () =
    let start = !i in
    while s.[!i] <> '"' && s.[!i] <> '\\' do incr i done;
    if s.[!i] = '"' then (incr i; String.sub s start (!i - 1 - start))
    else begin
      let b = Buffer.create 32 in
      Buffer.add_string b (String.sub s start (!i - start));
      let fin = ref false in
      while not !fin do
        let c = s.[!i] in
        incr i;
        if c = '"' then fin := true
        else if c <> '\\' then Buffer.add_char b c
        else begin
          let e = s.[!i] in
          incr i;
          match e with
          | 'n' -> Buffer.add_char b '\n'
          | 't' -> Buffer.add_char b '\t'
          | 'r' -> Buffer.add_char b '\r'
          | 'b' -> Buffer.add_char b '\b'
          | 'f' -> Buffer.add_char b '\012'
          | 'u' ->
              let cp = hex4 () in
              let cp =
                if cp >= 0xD800 && cp < 0xDC00 && s.[!i] = '\\' && s.[!i + 1] = 'u' then (
                  i := !i + 2;
                  0x10000 + ((cp - 0xD800) lsl 10) + (hex4 () - 0xDC00))
                else cp
              in
              Buffer.add_utf_8_uchar b (Uchar.of_int cp)
          | c -> Buffer.add_char b c
        end
      done;
      Buffer.contents b
    end
  in
  let rec value () =
    ws ();
    match s.[!i] with
    | '{' ->
        incr i;
        ws ();
        if s.[!i] = '}' then (incr i; Obj [])
        else
          let rec fields acc =
            ws ();
            expect '"';
            let k = string () in
            ws ();
            expect ':';
            let v = value () in
            ws ();
            let c = s.[!i] in
            incr i;
            match c with
            | ',' -> fields ((k, v) :: acc)
            | '}' -> Obj (List.rev ((k, v) :: acc))
            | _ -> failwith "object"
          in
          fields []
    | '[' ->
        incr i;
        ws ();
        if s.[!i] = ']' then (incr i; Arr [])
        else
          let rec items acc =
            let v = value () in
            ws ();
            let c = s.[!i] in
            incr i;
            match c with
            | ',' -> items (v :: acc)
            | ']' -> Arr (List.rev (v :: acc))
            | _ -> failwith "array"
          in
          items []
    | '"' -> incr i; Str (string ())
    | 't' -> i := !i + 4; Bool true
    | 'f' -> i := !i + 5; Bool false
    | 'n' -> i := !i + 4; Null
    | _ ->
        let start = !i in
        if s.[!i] = '-' then incr i;
        while !i < n && s.[!i] >= '0' && s.[!i] <= '9' do incr i done;
        if !i < n && (s.[!i] = '.' || s.[!i] = 'e' || s.[!i] = 'E') then begin
          while !i < n && (match s.[!i] with '0' .. '9' | '.' | 'e' | 'E' | '+' | '-' -> true | _ -> false) do incr i done;
          Float (float_of_string (String.sub s start (!i - start)))
        end
        else Int (int_of_string (String.sub s start (!i - start)))
  in
  value ()

type tally = {
  mutable objects : int; mutable arrays : int; mutable numbers : int; mutable sum : int;
  mutable strings : int; mutable bytes : int; mutable bools : int; mutable nulls : int;
}

let rec walk t = function
  | Null -> t.nulls <- t.nulls + 1
  | Bool _ -> t.bools <- t.bools + 1
  | Int n -> t.numbers <- t.numbers + 1; t.sum <- t.sum + n
  | Float f -> t.numbers <- t.numbers + 1; t.sum <- t.sum + int_of_float f
  | Str s -> t.strings <- t.strings + 1; t.bytes <- t.bytes + String.length s
  | Arr xs -> t.arrays <- t.arrays + 1; List.iter (walk t) xs
  | Obj fs -> t.objects <- t.objects + 1; List.iter (fun (_, v) -> walk t v) fs

let quoted b s =
  Buffer.add_char b '"';
  String.iter
    (function
      | '"' -> Buffer.add_string b "\\\""
      | '\\' -> Buffer.add_string b "\\\\"
      | '\n' -> Buffer.add_string b "\\n"
      | '\t' -> Buffer.add_string b "\\t"
      | '\r' -> Buffer.add_string b "\\r"
      | c when Char.code c < 0x20 -> Buffer.add_string b (Printf.sprintf "\\u%04x" (Char.code c))
      | c -> Buffer.add_char b c)
    s;
  Buffer.add_char b '"'

let rec emit b = function
  | Null -> Buffer.add_string b "null"
  | Bool v -> Buffer.add_string b (if v then "true" else "false")
  | Int n -> Buffer.add_string b (string_of_int n)
  | Float f -> Buffer.add_string b (Printf.sprintf "%.17g" f)
  | Str s -> quoted b s
  | Arr xs ->
      Buffer.add_char b '[';
      List.iteri (fun i x -> if i > 0 then Buffer.add_char b ','; emit b x) xs;
      Buffer.add_char b ']'
  | Obj fs ->
      Buffer.add_char b '{';
      List.iteri
        (fun i (k, x) ->
          if i > 0 then Buffer.add_char b ',';
          quoted b k;
          Buffer.add_char b ':';
          emit b x)
        fs;
      Buffer.add_char b '}'

let () =
  let text = try In_channel.with_open_bin "input.json" In_channel.input_all with Sys_error _ -> print_endline "no input.json"; exit 1 in
  let root = parse text in
  let t = { objects = 0; arrays = 0; numbers = 0; sum = 0; strings = 0; bytes = 0; bools = 0; nulls = 0 } in
  walk t root;
  let b = Buffer.create (1 lsl 16) in
  emit b root;
  Printf.printf "objects %d arrays %d numbers %d sum %d strings %d bytes %d bools %d nulls %d\nlength %d\n"
    t.objects t.arrays t.numbers t.sum t.strings t.bytes t.bools t.nulls (Buffer.length b)
