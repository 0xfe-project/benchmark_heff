// graph: a random directed graph of 1M nodes and 5M weighted edges (u, v,
// w drawn from MINSTD, x = x * 48271 % 2147483647 from 42: u and v x % V,
// w x % 100 + 1; adjacency lists, read in that order), a breadth-first
// search from node 0 (a vector as the queue) and Dijkstra's shortest paths
// from node 0 (a binary heap written here on two vectors -- std has no
// priority queue -- stale entries skipped).  Prints for each how many
// nodes it reached, the sum and the largest of their depths or distances.
// The vectors are local variables, updated in place.
module main

type adj
  ANil
  ACons(v : int, w : int, rest : adj)

val nv = 1000000
val ne = 5000000
val inf = 1000000000000000

fun rev(a : adj, acc : adj) : adj
  match a
    ANil -> acc
    ACons(v, w, rest) -> rev(rest, ACons(v, w, acc))

fun foreach(a : adj, f : (int, int) -> e ()) : e ()
  match a
    ANil -> ()
    ACons(v, w, rest) ->
      f(v, w)
      foreach(rest, f)

fun stats(a : vector<int>, ok : int -> bool) : (int, int, int)
  var r := 0
  var s := 0
  var m := 0
  a.foreach fn(d)
    if ok(d) then
      r := r + 1
      s := s + d
      m := max(m, d)
  (r, s, m)

fun build() : <div,exn> vector<adj>
  var x := 42
  fun next()
    x := (x * 48271) % 2147483647
    x
  var adj := vector(nv, ANil)
  for(1, ne) fn(_)
    val u = next() % nv
    val v = next() % nv
    val w = next() % 100 + 1
    adj[u] := ACons(v, w, adj[u])
  for(0, nv - 1) fn(i)
    adj[i] := rev(adj[i], ANil)
  adj

fun bfs(adj : vector<adj>) : <div,exn> vector<int>
  var depth := vector(nv, -1)
  var queue := vector(nv, 0)
  var qh := 0
  var qt := 1
  depth[0] := 0
  while { qh < qt }
    val u = queue[qh]
    qh := qh + 1
    val du = depth[u] + 1
    adj[u].foreach fn(v, _)
      if depth[v] < 0 then
        depth[v] := du
        queue[qt] := v
        qt := qt + 1
  depth

fun dijkstra(adj : vector<adj>) : <div,exn> vector<int>
  var dist := vector(nv, inf)
  var hd := vector(ne + 1, 0)
  var hv := vector(ne + 1, 0)
  var hn := 0
  // sift a hole at i up for d; the slot it stops at
  fun up(i : int, d : int) : <local<_h>,exn,div> int
    if i == 0 then i
    else
      val p = (i - 1) / 2
      if hd[p] <= d then i
      else
        hd[i] := hd[p]
        hv[i] := hv[p]
        up(p, d)
  fun push(d : int, v : int)
    val i = up(hn, d)
    hn := hn + 1
    hd[i] := d
    hv[i] := v
  // sift a hole at i down for d (hn entries); the slot it stops at
  fun down(i : int, d : int) : <local<_h>,exn,div> int
    val c0 = 2 * i + 1
    if c0 >= hn then i
    else
      val c = if c0 + 1 < hn && hd[c0 + 1] < hd[c0] then c0 + 1 else c0
      if hd[c] >= d then i
      else
        hd[i] := hd[c]
        hv[i] := hv[c]
        down(c, d)
  dist[0] := 0
  push(0, 0)
  while { hn > 0 }
    val d = hd[0]
    val u = hv[0]
    hn := hn - 1
    val ld = hd[hn]
    val lv = hv[hn]
    val i = down(0, ld)
    hd[i] := ld
    hv[i] := lv
    if d <= dist[u] then
      adj[u].foreach fn(v, w)
        val nd = d + w
        if nd < dist[v] then
          dist[v] := nd
          push(nd, v)
  dist

pub fun main()
  val adj = build()
  val (r, s, m) = stats(bfs(adj), fn(d) d >= 0)
  println("bfs reached " ++ r.show ++ " depthsum " ++ s.show ++ " maxdepth " ++ m.show)
  val (r2, s2, m2) = stats(dijkstra(adj), fn(d) d != inf)
  println("dijkstra reached " ++ r2.show ++ " distsum " ++ s2.show ++ " maxdist " ++ m2.show)
