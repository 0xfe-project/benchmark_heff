// fib: the doubly recursive Fibonacci, fib N.
const N = 40;

function fib(k) {
  return k < 2 ? k : fib(k - 1) + fib(k - 2);
}

console.log(String(fib(N)));
