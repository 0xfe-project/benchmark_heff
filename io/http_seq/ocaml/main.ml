(* http_seq: N GETs of BASE/item/I, one after another, over one TCP
   connection kept alive (the stdlib has no HTTP client: a minimal
   HTTP/1.1 one over Unix sockets, Content-Length bodies): the bodies'
   bytes added up. *)
type conn = { ic : in_channel; oc : out_channel; host : string }

let host_of base =
  let b = if String.starts_with ~prefix:"http://" base then String.sub base 7 (String.length base - 7) else base in
  match String.index_opt b '/' with Some i -> String.sub b 0 i | None -> b

let connect base =
  let host = host_of base in
  let h, p = match String.split_on_char ':' host with [h; p] -> h, int_of_string p | _ -> host, 80 in
  let s = Unix.socket Unix.PF_INET Unix.SOCK_STREAM 0 in
  Unix.setsockopt s Unix.TCP_NODELAY true;
  Unix.connect s (Unix.ADDR_INET (Unix.inet_addr_of_string h, p));
  { ic = Unix.in_channel_of_descr s; oc = Unix.out_channel_of_descr s; host }

let strip l = let n = String.length l in if n > 0 && l.[n - 1] = '\r' then String.sub l 0 (n - 1) else l

let get c path =
  Printf.fprintf c.oc "GET %s HTTP/1.1\r\nHost: %s\r\n\r\n" path c.host;
  flush c.oc;
  let status = strip (input_line c.ic) in
  if not (String.starts_with ~prefix:"HTTP/1.1 200" status) then failwith status;
  let len = ref 0 in
  let rec headers () =
    let l = strip (input_line c.ic) in
    if l <> "" then begin
      (match String.index_opt l ':' with
       | Some i when String.lowercase_ascii (String.sub l 0 i) = "content-length" ->
         len := int_of_string (String.trim (String.sub l (i + 1) (String.length l - i - 1)))
       | _ -> ());
      headers ()
    end
  in
  headers ();
  really_input_string c.ic !len

let () =
  if Array.length Sys.argv < 3 then (print_endline "main BASE N"; exit 1);
  let n = int_of_string Sys.argv.(2) in
  let c = connect Sys.argv.(1) in
  let bytes = ref 0 in
  for i = 0 to n - 1 do bytes := !bytes + String.length (get c (Printf.sprintf "/item/%d" i)) done;
  Printf.printf "requests %d bytes %d\n" n !bytes
