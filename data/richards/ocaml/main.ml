let rounds = 1000
let count = 10000

let idle_id = 0
let worker_id = 1
let handler_a = 2
let handler_b = 3
let device_a = 4
let device_b = 5

type kind = Data | Work

type queue = Empty | Packet of packet

and packet = {
  mutable link : queue;
  mutable dest : int;
  kind : kind;
  mutable index : int;
  letters : int array;
}

type tcb = {
  id : int;
  below : tcb option;
  priority : int;
  mutable held : bool;
  mutable waiting : bool;
  mutable pending : bool;
  mutable queue : queue;
  task : task;
}

and task = {
  run : scheduler -> tcb -> queue -> tcb option;
  trace : unit -> int;
}

and scheduler = {
  mutable blocks : tcb array;
  mutable queued : int;
  mutable holds : int;
}

let rec last p = match p.link with Empty -> p | Packet next -> last next

let append queue p =
  p.link <- Empty;
  match queue with
  | Empty -> Packet p
  | Packet first -> (last first).link <- Packet p; queue

let suspend current = current.waiting <- true; Some current

let hold s current =
  s.holds <- s.holds + 1;
  current.held <- true;
  current.below

let higher current t = Some (if t.priority > current.priority then t else current)

let release s current id =
  let t = s.blocks.(id) in
  t.held <- false;
  higher current t

let send s current p =
  let t = s.blocks.(p.dest) in
  s.queued <- s.queued + 1;
  p.dest <- current.id;
  let first = t.queue == Empty in
  t.queue <- append t.queue p;
  if first then (t.pending <- true; higher current t) else Some current

let untraced () = 0

let idle () =
  let seed = ref 1 and left = ref count in
  let run s current _ =
    decr left;
    if !left = 0 then hold s current
    else if !seed land 1 = 0 then (seed := !seed lsr 1; release s current device_a)
    else (seed := (!seed lsr 1) lxor 0xD008; release s current device_b)
  in
  { run; trace = (fun () -> !seed) }

let worker start =
  let target = ref handler_a and letter = ref start in
  let run s current = function
    | Empty -> suspend current
    | Packet p ->
      target := if !target = handler_a then handler_b else handler_a;
      p.dest <- !target;
      p.index <- 0;
      for i = 0 to 3 do
        letter := if !letter >= 26 then 1 else !letter + 1;
        p.letters.(i) <- !letter
      done;
      send s current p
  in
  { run; trace = (fun () -> !letter) }

let handler () =
  let works = ref Empty and datas = ref Empty in
  let run s current packet =
    (match packet with
     | Packet ({ kind = Work; _ } as p) -> works := append !works p
     | Packet p -> datas := append !datas p
     | Empty -> ());
    match !works, !datas with
    | Packet work, _ when work.index = 4 -> works := work.link; send s current work
    | Packet work, Packet data ->
      datas := data.link;
      data.index <- work.letters.(work.index);
      work.index <- work.index + 1;
      send s current data
    | _ -> suspend current
  in
  { run; trace = untraced }

let device () =
  let kept = ref Empty in
  let run s current = function
    | Packet _ as packet -> kept := packet; hold s current
    | Empty ->
      match !kept with
      | Empty -> suspend current
      | Packet p -> kept := Empty; send s current p
  in
  { run; trace = untraced }

let packets n dest kind =
  let rec go n link =
    if n = 0 then link
    else go (n - 1) (Packet { link; dest; kind; index = 0; letters = Array.make 4 0 })
  in
  go n Empty

let rec schedule s = function
  | None -> ()
  | Some t ->
    if t.held || (t.waiting && not t.pending) then schedule s t.below
    else
      match t.queue with
      | Packet p when t.waiting ->
        t.queue <- p.link;
        t.waiting <- false;
        t.pending <- p.link != Empty;
        schedule s (t.task.run s t (Packet p))
      | _ -> schedule s (t.task.run s t Empty)

let simulate round =
  let add below (id, queue, task) =
    Some { id; below; priority = id * 1000; held = false; waiting = id <> idle_id;
           pending = queue != Empty; queue; task }
  in
  let top =
    List.fold_left add None
      [ idle_id, Empty, idle ();
        worker_id, packets 2 worker_id Work, worker (round mod 26);
        handler_a, packets 3 device_a Data, handler ();
        handler_b, packets 3 device_b Data, handler ();
        device_a, Empty, device ();
        device_b, Empty, device () ]
  in
  let rec below acc = function None -> acc | Some t -> below (t :: acc) t.below in
  let s = { blocks = Array.of_list (below [] top); queued = 0; holds = 0 } in
  schedule s top;
  s.queued, s.holds, Array.fold_left (fun sum t -> sum + t.task.trace ()) 0 s.blocks

let () =
  let queued = ref 0 and holds = ref 0 and check = ref 0 in
  for round = 0 to rounds - 1 do
    let q, h, trace = simulate round in
    queued := !queued + q;
    holds := !holds + h;
    check := (!check * 31 + trace) mod 1000000007
  done;
  Printf.printf "queued %d\nholds %d\ncheck %d\n" !queued !holds !check
