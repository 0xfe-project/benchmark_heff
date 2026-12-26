// fib: the doubly recursive Fibonacci, fib N.
let N = 40

func fib(_ k: Int) -> Int { k < 2 ? k : fib(k - 1) + fib(k - 2) }

print(fib(N))
