// longlived: many small long-lived objects: 1M records (id, a name string of
// its own, a score) in a vector live for the whole run, and 10 passes each
// replace every record by a new one (same id and name, score rehashed, by
// record update): 10M records made and dropped beside the 1M live ones.
// Prints the count, the names' total length and the scores' sum.
module main

struct record
  id : int
  name : string
  score : int

val n = 1000000
val passes = 10

pub fun main()
  var x := 42
  var recs := vector-init(n) fn(i)
    x := (x * 48271) % 2147483647
    Record(i, "item" ++ i.show, x % 1000)
  for(0, passes - 1) fn(p)
    for(0, n - 1) fn(i)
      val old = recs[i]
      recs[i] := old(score = (old.score * 31 + i + p) % 1000003)
  var names := 0
  var sum := 0
  var maxid := 0
  recs.foreach fn(r)
    names := names + r.name.count
    sum := sum + r.score
    maxid := max(maxid, r.id)
  println("records " ++ n.show ++ " names " ++ names.show ++ " checksum " ++ sum.show)
