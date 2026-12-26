// quicksort: N Ints (x = x * 48271 % 2147483647 from 5, each x % 1e9)
// sorted in place by a hand-written quicksort: median of three, Hoare
// partition, insertion sort below 16 elements.  Then the first, median and
// last, the number of distinct values and the sum of (i + 1) * a[i] mod
// 1e9+7.  Koka's std has no mutable array type (std/data/array is empty),
// so a vector in a local variable, read by a[i] and assigned in place by
// a[i] := x (the vector being unique); the sort's loops are recursive
// functions local to the variable's scope.
val n = 5000000
val p = 1000000007

// the N draws
fun draws() : <div,exn> vector<int>
  var x := 5
  var a := vector(n, 0)
  for(0, n - 1) fn(i)
    x := x * 48271 % 2147483647
    a[i] := x % 1000000000
  a

fun sorted( v : vector<int> ) : <div,exn> vector<int>
  var a := v
  fun swap(i : int, j : int)
    val t = a[i]
    a[i] := a[j]
    a[j] := t
  // (where `v` goes, the elements above it moved up one)
  fun shift(lo : int, v : int, m : int)
    if m >= lo && a[m] > v then
      a[m + 1] := a[m]
      shift(lo, v, m - 1)
    else m
  fun insertion(lo : int, k : int, hi : int)
    if k <= hi then
      val v = a[k]
      a[shift(lo, v, k - 1) + 1] := v
      insertion(lo, k + 1, hi)
  fun up(i : int, pivot : int)
    if a[i] < pivot then up(i + 1, pivot) else i
  fun down(j : int, pivot : int)
    if a[j] > pivot then down(j - 1, pivot) else j
  fun partition(i0 : int, j0 : int, pivot : int)
    val i = up(i0 + 1, pivot)
    val j = down(j0 - 1, pivot)
    if i >= j then j
    else
      swap(i, j)
      partition(i, j, pivot)
  fun quicksort(lo : int, hi : int)
    if hi - lo < 16 then insertion(lo, lo + 1, hi)
    else
      val mid = lo + (hi - lo) / 2
      if a[mid] < a[lo] then swap(lo, mid)
      if a[hi] < a[lo] then swap(lo, hi)
      if a[hi] < a[mid] then swap(mid, hi)
      val j = partition(lo - 1, hi + 1, a[mid])
      quicksort(lo, j)
      quicksort(j + 1, hi)
  quicksort(0, a.length - 1)
  a

pub fun main()
  val a = sorted(draws())
  var distinct := 1
  var check := 0
  a.foreach-indexed fn(i, v)
    if i > 0 && v != a[i - 1] then distinct := distinct + 1
    check := (check + (i + 1) * v) % p
  println("n " ++ n.show)
  println("first " ++ a[0].show)
  println("median " ++ a[n / 2].show)
  println("last " ++ a[n - 1].show)
  println("distinct " ++ distinct.show)
  println("check " ++ check.show)
