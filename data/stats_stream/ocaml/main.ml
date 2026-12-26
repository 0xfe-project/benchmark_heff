(* stats_stream: N MINSTD samples folded into running statistics: an
   immutable Stats record replaced each sample by a new one (every field
   changes, so no { s with .. }) threaded through the loop, immutable CatStats records
   in an array (each slot set to an updated copy), an int array histogram,
   and a Queue (the stdlib's mutable FIFO) for the sliding window. *)
let n = 100_000_000
let w = 1000
let p = 1000000007

type stats = { count : int; total : int; sumsq : int; minv : int; maxv : int; run : int; longest : int; lastv : int }
type cat_stats = { cn : int; csum : int; cmax : int }

let add s v =
  let run = if v > s.lastv then s.run + 1 else 1 in
  { count = s.count + 1;
    total = s.total + v;
    sumsq = (s.sumsq + v * v) mod p;
    minv = Int.min s.minv v;
    maxv = Int.max s.maxv v;
    run;
    longest = Int.max s.longest run;
    lastv = v }

let add_cat c v = { cn = c.cn + 1; csum = c.csum + v; cmax = Int.max c.cmax v }

let () =
  let cats = Array.make 16 { cn = 0; csum = 0; cmax = -1 } in
  let hist = Array.make 100 0 in
  let window = Queue.create () in
  let rec loop i x s wsum wtotal wmax =
    if i = n then (s, wtotal, wmax)
    else begin
      let x = x * 48271 mod 2147483647 in
      let v = x mod 10000 in
      let c = x / 10000 mod 16 in
      cats.(c) <- add_cat cats.(c) v;
      hist.(v / 100) <- hist.(v / 100) + 1;
      let wsum = if Queue.length window = w then wsum - Queue.pop window else wsum in
      Queue.push v window;
      let wsum = wsum + v in
      if Queue.length window = w then loop (i + 1) x (add s v) wsum ((wtotal + wsum) mod p) (Int.max wmax wsum)
      else loop (i + 1) x (add s v) wsum wtotal wmax
    end
  in
  let s0 = { count = 0; total = 0; sumsq = 0; minv = 10000; maxv = -1; run = 0; longest = 0; lastv = -1 } in
  let s, wtotal, wmax = loop 0 3 s0 0 0 0 in
  let k = ref 0 in
  Array.iteri (fun c cs -> k := (!k + (c + 1) * ((cs.cn + cs.csum mod p + cs.cmax) mod p)) mod p) cats;
  let h = ref 0 in
  Array.iteri (fun b cnt -> h := (!h + (b + 1) * cnt) mod p) hist;
  Printf.printf "count %d\ntotal %d\nsumsq %d\nmin %d\nmax %d\nlongest %d\ncats %d\nhist %d\nwtotal %d\nwmax %d\n"
    s.count s.total s.sumsq s.minv s.maxv s.longest !k !h wtotal wmax
