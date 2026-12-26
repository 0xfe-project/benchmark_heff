// resume_nontail: what the handler does after each resumption, written
// direct: run(i) = i == 0 ? 10 : operator(i, run(i - 1)), plain non-tail
// recursion N deep; R runs, at depths N + r % 7, summed.
@inline(__always) func op(_ x: Int, _ y: Int) -> Int {
  return abs(x - 503 * y + 37) % 1009
}

@inline(never) func run(_ i: Int) -> Int {
  if i == 0 { return 10 }
  return op(i, run(i - 1))
}

func main() {
  let n = 10000
  let rounds = 20000
  var total = 0
  for r in 0..<rounds { total += run(n + r % 7) }
  print(total)
}

main()
