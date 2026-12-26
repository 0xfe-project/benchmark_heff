(* csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
   may be quoted, "" a quote inside) parsed by a hand-written RFC 4180
   state machine (the standard library has no CSV), and per city (a
   Hashtbl): rows, the sum of the amounts (in cents), the sum of the
   quantities and the largest amount; the cities in byte order. *)
type city = { mutable rows : int; mutable cents : int; mutable qty : int; mutable max : int }

let number s =
  let v = ref 0 in
  String.iter (fun c -> if c <> '.' then v := (!v * 10) + Char.code c - 48) s;
  !v

let () =
  let s = try In_channel.with_open_bin "input.csv" In_channel.input_all with Sys_error _ -> print_endline "no input.csv"; exit 1 in
  let n = String.length s in
  let i = ref (String.index s '\n' + 1) in
  let cities = Hashtbl.create 64 and rows = ref 0 in
  let field = Array.make 8 "" in
  let b = Buffer.create 64 in
  while !i < n do
    let k = ref 0 and fin = ref false in
    while not !fin do
      if s.[!i] = '"' then begin
        Buffer.clear b;
        incr i;
        let closed = ref false in
        while not !closed do
          if s.[!i] = '"' then
            if !i + 1 < n && s.[!i + 1] = '"' then (Buffer.add_char b '"'; i := !i + 2) else (incr i; closed := true)
          else (Buffer.add_char b s.[!i]; incr i)
        done;
        if !k < 8 then field.(!k) <- Buffer.contents b
      end
      else begin
        let st = !i in
        while !i < n && s.[!i] <> ',' && s.[!i] <> '\n' do incr i done;
        if !k < 8 then field.(!k) <- String.sub s st (!i - st)
      end;
      incr k;
      if !i >= n || s.[!i] = '\n' then fin := true;
      incr i
    done;
    incr rows;
    let cents = number field.(3) and qty = number field.(4) in
    let c =
      match Hashtbl.find_opt cities field.(2) with
      | Some c -> c
      | None -> let c = { rows = 0; cents = 0; qty = 0; max = 0 } in Hashtbl.add cities field.(2) c; c
    in
    c.rows <- c.rows + 1;
    c.cents <- c.cents + cents;
    c.qty <- c.qty + qty;
    if cents > c.max then c.max <- cents
  done;
  Printf.printf "rows %d\n" !rows;
  Hashtbl.fold (fun k c acc -> (k, c) :: acc) cities []
  |> List.sort (fun (a, _) (b, _) -> String.compare a b)
  |> List.iter (fun (k, c) -> Printf.printf "%s %d %d %d %d\n" k c.rows c.cents c.qty c.max)
