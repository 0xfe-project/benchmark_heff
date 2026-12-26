#lang racket/base
;; fib: the doubly recursive Fibonacci, fib N, on fixnums.
(require racket/fixnum)

(define N 40)

(define (fib k) (if (fx< k 2) k (fx+ (fib (fx- k 1)) (fib (fx- k 2)))))

(displayln (fib N))
