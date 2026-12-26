// handler_sieve: the sum of the primes below N, each prime found adding a
// test in front of the others: a chain of closures, newest first,
// test(e) = e % p != 0 && old(e), the base always true.  Each candidate is
// asked of the newest test.
func extend(_ p: Int, _ old: @escaping (Int) -> Bool) -> (Int) -> Bool {
  return { e in e % p != 0 && old(e) }
}

func main() {
  let n = 40000
  var test: (Int) -> Bool = { _ in true }
  var a = 0
  for i in 2..<n {
    if test(i) {
      test = extend(i, test)
      a += i
    }
  }
  print(a)
}

main()
