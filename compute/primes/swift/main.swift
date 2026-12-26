// primes: the primes below N counted by a sieve of Eratosthenes over a
// byte for each number ([UInt8], 1 = perhaps prime): for each p from 2
// while p * p < N whose byte is still 1, its multiples from p * p crossed
// off; then the bytes from 2 on counted.
let LIMIT = 5_000_000

func main() {
  var sieve = [UInt8](repeating: 1, count: LIMIT)
  var p = 2
  while p * p < LIMIT {
    if sieve[p] != 0 {
      var j = p * p
      while j < LIMIT { sieve[j] = 0; j += p }
    }
    p += 1
  }
  var acc = 0
  for i in 2..<LIMIT { acc += Int(sieve[i]) }
  print(acc)
}

main()
