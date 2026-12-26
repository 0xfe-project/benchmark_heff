(* graph: a random directed graph of 1M nodes and 5M weighted edges (u, v,
   w drawn from MINSTD, x = x * 48271 mod 2147483647 from 42: u and v
   x mod V, w x mod 100 + 1; adjacency lists, read in that order), a
   breadth-first search from node 0 (Queue) and Dijkstra's shortest paths
   from node 0 (a Set of (distance, node) as the priority queue: the
   standard library has no heap).  Prints for each how many nodes it
   reached, the sum and the largest of their depths or distances. *)
module PQ = Set.Make (struct
  type t = int * int
  let compare (a, b) (c, d) = if a <> c then Int.compare a c else Int.compare b d
end)

let nv = 1000000
let ne = 5000000

let () =
  let adj = Array.make nv [] and x = ref 42 in
  let next () = x := !x * 48271 mod 2147483647; !x in
  for _ = 1 to ne do
    let u = next () mod nv in
    let v = next () mod nv in
    let w = (next () mod 100) + 1 in
    adj.(u) <- (v, w) :: adj.(u)
  done;
  Array.iteri (fun i l -> adj.(i) <- List.rev l) adj;
  let depth = Array.make nv (-1) and q = Queue.create () in
  depth.(0) <- 0;
  Queue.add 0 q;
  while not (Queue.is_empty q) do
    let u = Queue.pop q in
    List.iter (fun (v, _) -> if depth.(v) < 0 then (depth.(v) <- depth.(u) + 1; Queue.add v q)) adj.(u)
  done;
  let stats a ok =
    Array.fold_left (fun (r, s, m) d -> if ok d then (r + 1, s + d, max m d) else (r, s, m)) (0, 0, 0) a
  in
  let r, s, m = stats depth (fun d -> d >= 0) in
  Printf.printf "bfs reached %d depthsum %d maxdepth %d\n" r s m;
  let dist = Array.make nv max_int in
  dist.(0) <- 0;
  let pq = ref (PQ.singleton (0, 0)) in
  while not (PQ.is_empty !pq) do
    let (d, u) as top = PQ.min_elt !pq in
    pq := PQ.remove top !pq;
    if d <= dist.(u) then
      List.iter
        (fun (v, w) ->
          let nd = d + w in
          if nd < dist.(v) then (dist.(v) <- nd; pq := PQ.add (nd, v) !pq))
        adj.(u)
  done;
  let r, s, m = stats dist (fun d -> d <> max_int) in
  Printf.printf "dijkstra reached %d distsum %d maxdist %d\n" r s m
