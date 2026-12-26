// stats_stream: N MINSTD samples folded into running statistics: a stats
// struct in a local var, replaced each sample by record update
// (s(count = ..)) -- reused in place by Perceus as it is unique -- a vector
// of catstats structs and a vector histogram (local vars, set in place),
// and a ring buffer on a vector for the sliding window (std has no deque).
module main

struct stats
  count : int
  total : int
  sumsq : int
  minv : int
  maxv : int
  run : int
  longest : int
  lastv : int

struct catstats
  n : int
  sum : int
  maxv : int

val nsamples = 100000000
val w = 1000
val p = 1000000007

fun add(s : stats, v : int) : stats
  val r = if v > s.lastv then s.run + 1 else 1
  s(count = s.count + 1, total = s.total + v, sumsq = (s.sumsq + v * v) % p,
    minv = min(s.minv, v), maxv = max(s.maxv, v), run = r,
    longest = max(s.longest, r), lastv = v)

fun add-cat(c : catstats, v : int) : catstats
  c(n = c.n + 1, sum = c.sum + v, maxv = max(c.maxv, v))

pub fun main()
  var st := Stats(0, 0, 0, 10000, -1, 0, 0, -1)
  var cats := vector(16, Catstats(0, 0, -1))
  var hist := vector(100, 0)
  var ring := vector(w, 0)
  var head := 0
  var len := 0
  var wsum := 0
  var wtotal := 0
  var wmax := 0
  var x := 3
  for(1, nsamples) fn(_)
    x := (x * 48271) % 2147483647
    val v = x % 10000
    val c = (x / 10000) % 16
    st := st.add(v)
    cats[c] := cats[c].add-cat(v)
    hist[v / 100] := hist[v / 100] + 1
    if len == w then wsum := wsum - ring[head] else len := len + 1
    ring[head] := v
    head := (head + 1) % w
    wsum := wsum + v
    if len == w then
      wtotal := (wtotal + wsum) % p
      wmax := max(wmax, wsum)
  var k := 0
  for(0, 15) fn(c)
    val cs = cats[c]
    k := (k + (c + 1) * ((cs.n + cs.sum % p + cs.maxv) % p)) % p
  var h := 0
  for(0, 99) fn(b)
    h := (h + (b + 1) * hist[b]) % p
  println("count " ++ st.count.show ++ "\ntotal " ++ st.total.show ++ "\nsumsq " ++ st.sumsq.show ++
          "\nmin " ++ st.minv.show ++ "\nmax " ++ st.maxv.show ++ "\nlongest " ++ st.longest.show ++
          "\ncats " ++ k.show ++ "\nhist " ++ h.show ++ "\nwtotal " ++ wtotal.show ++ "\nwmax " ++ wmax.show)
