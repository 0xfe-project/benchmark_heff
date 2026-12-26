(* lru_cache: an LRU cache of C entries from Int keys to a use count,
   driven by N accesses whose keys come from MINSTD (x = x * 48271 mod
   2147483647, from 7): r mod 4 = 0 picks (r / 4) mod 1000000, else
   (r / 4) mod 100000.  A hit bumps the count and makes the entry the most
   recently used; a miss evicts the least recently used one when full
   (evsum += key * count) and inserts the key with count 1.  At the end
   check = sum over the entries, most recently used first, of
   (rank + 1) * (key + count), mod P.
   A Hashtbl from key to node over a doubly linked list of mutable
   records (head the most recent, tail the least). *)

let c = 200000
let n = 10000000
let p = 1000000007

type node = {
  key : int;
  mutable count : int;
  mutable prev : node option;
  mutable next : node option;
}

type lru = {
  table : (int, node) Hashtbl.t;
  mutable head : node option;
  mutable tail : node option;
}

let unlink lru node =
  (match node.prev with Some pr -> pr.next <- node.next | None -> lru.head <- node.next);
  (match node.next with Some nx -> nx.prev <- node.prev | None -> lru.tail <- node.prev);
  node.prev <- None;
  node.next <- None

let push_front lru node =
  node.next <- lru.head;
  (match lru.head with Some h -> h.prev <- Some node | None -> lru.tail <- Some node);
  lru.head <- Some node

let () =
  let lru = { table = Hashtbl.create c; head = None; tail = None } in
  let hits = ref 0 and misses = ref 0 and evictions = ref 0 and evsum = ref 0 in
  let x = ref 7 in
  for _ = 1 to n do
    x := !x * 48271 mod 2147483647;
    let r = !x in
    let key = if r mod 4 = 0 then r / 4 mod 1000000 else r / 4 mod 100000 in
    match Hashtbl.find_opt lru.table key with
    | Some node ->
        incr hits;
        node.count <- node.count + 1;
        (match lru.head with
         | Some h when h == node -> ()
         | _ ->
             unlink lru node;
             push_front lru node)
    | None ->
        incr misses;
        if Hashtbl.length lru.table = c then begin
          match lru.tail with
          | Some old ->
              unlink lru old;
              Hashtbl.remove lru.table old.key;
              incr evictions;
              evsum := (!evsum + old.key * old.count) mod p
          | None -> ()
        end;
        let node = { key; count = 1; prev = None; next = None } in
        Hashtbl.replace lru.table key node;
        push_front lru node
  done;
  let check = ref 0 and rank = ref 0 in
  let rec walk = function
    | None -> ()
    | Some node ->
        incr rank;
        check := (!check + !rank * (node.key + node.count)) mod p;
        walk node.next
  in
  walk lru.head;
  Printf.printf "hits %d\nmisses %d\nevictions %d\nevsum %d\ncheck %d\n" !hits !misses !evictions !evsum !check
