let greeting = "Hello, World!"

type request = { target : string; close : bool }

let line_of input =
  let line = input_line input in
  let n = String.length line in
  if n > 0 && line.[n - 1] = '\r' then String.sub line 0 (n - 1) else line

let rec read_headers input close =
  match line_of input with
  | "" -> close
  | line ->
    let colon = String.index line ':' in
    let name = String.lowercase_ascii (String.sub line 0 colon) in
    let value = String.trim (String.sub line (colon + 1) (String.length line - colon - 1)) in
    read_headers input (close || (name = "connection" && String.lowercase_ascii value = "close"))

let read_request input =
  match String.split_on_char ' ' (line_of input) with
  | [ "GET"; target; "HTTP/1.1" ] -> { target; close = read_headers input false }
  | _ -> failwith "bad request"

let respond output status kind body =
  Printf.fprintf output "HTTP/1.1 %s\r\nContent-Type: %s\r\nContent-Length: %d\r\n\r\n%s" status kind
    (String.length body) body;
  flush output

let plaintext = ref 0
let json = ref 0
let bytes = ref 0

let answer output target =
  if target = "/plaintext" then begin
    respond output "200 OK" "text/plain" greeting;
    incr plaintext;
    bytes := !bytes + String.length greeting
  end
  else if String.starts_with ~prefix:"/json/" target then begin
    let id = int_of_string (String.sub target 6 (String.length target - 6)) in
    let body = Printf.sprintf "{\"id\":%d,\"message\":\"%s\"}" id greeting in
    respond output "200 OK" "application/json" body;
    incr json;
    bytes := !bytes + String.length body
  end
  else if target = "/quit" then begin
    Printf.printf "plaintext %d json %d bytes %d\n" !plaintext !json !bytes;
    exit 0
  end
  else respond output "404 Not Found" "text/plain" "not found"

let rec serve input output =
  let request = read_request input in
  answer output request.target;
  if not request.close then serve input output

let () =
  if Array.length Sys.argv < 2 then (print_endline "main PORT"; exit 1);
  Sys.set_signal Sys.sigpipe Sys.Signal_ignore;
  let listener = Unix.socket Unix.PF_INET Unix.SOCK_STREAM 0 in
  Unix.setsockopt listener Unix.SO_REUSEADDR true;
  Unix.bind listener (Unix.ADDR_INET (Unix.inet_addr_loopback, int_of_string Sys.argv.(1)));
  Unix.listen listener 128;
  while true do
    let connection, _ = Unix.accept listener in
    Unix.setsockopt connection Unix.TCP_NODELAY true;
    (try serve (Unix.in_channel_of_descr connection) (Unix.out_channel_of_descr connection)
     with End_of_file | Sys_error _ | Failure _ | Not_found -> ());
    Unix.close connection
  done
