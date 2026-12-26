#lang racket/base
;; primes: the primes below N counted by a sieve of Eratosthenes over a
;; byte string (a byte for each number, 1: perhaps prime): for each p from 2
;; while p * p < N whose byte is still 1, its multiples from p * p crossed
;; off; then the bytes from 2 on counted.
(require racket/fixnum)

(define LIMIT 5000000)

(define sieve (make-bytes LIMIT 1))
(let loop ([p 2])
  (when (fx< (fx* p p) LIMIT)
    (when (fx= (bytes-ref sieve p) 1)
      (let cross ([j (fx* p p)])
        (when (fx< j LIMIT)
          (bytes-set! sieve j 0)
          (cross (fx+ j p)))))
    (loop (fx+ p 1))))
(displayln
 (let count ([i 2] [acc 0])
   (if (fx= i LIMIT) acc (count (fx+ i 1) (fx+ acc (bytes-ref sieve i))))))
