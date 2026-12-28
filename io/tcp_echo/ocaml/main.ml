let size = 64
let cycle = 95

let rec read_exactly socket reply have =
  if have < size then
    match Unix.read socket reply have (size - have) with
    | 0 -> failwith "connection closed"
    | n -> read_exactly socket reply (have + n)

let () =
  if Array.length Sys.argv < 4 then (print_endline "main HOST PORT ROUNDS"; exit 1);
  let rounds = int_of_string Sys.argv.(3) in
  let pattern = Bytes.init (cycle + size) (fun j -> Char.chr (32 + j mod cycle)) in
  let socket = Unix.socket Unix.PF_INET Unix.SOCK_STREAM 0 in
  Unix.setsockopt socket Unix.TCP_NODELAY true;
  Unix.connect socket (Unix.ADDR_INET (Unix.inet_addr_of_string Sys.argv.(1), int_of_string Sys.argv.(2)));
  let reply = Bytes.create size in
  let bytes = ref 0 and sum = ref 0 in
  for i = 0 to rounds - 1 do
    if Unix.write socket pattern (i mod cycle) size <> size then failwith "short write";
    read_exactly socket reply 0;
    bytes := !bytes + size;
    sum := !sum + Char.code (Bytes.get reply (i mod size))
  done;
  Unix.close socket;
  Printf.printf "rounds %d bytes %d sum %d\n" rounds !bytes !sum
