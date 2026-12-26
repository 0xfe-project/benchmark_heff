#lang racket/base
;; int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix).
;; Racket's exact integers are unbounded (fixnums are 61 bits, then
;; bignums): each step's product is computed exactly, masked to 64 bits and
;; turned back into a signed value, so that arithmetic-shift by -29 is the
;; arithmetic shift right of an Int64.
(define STEPS 200000000)
(define M #xFFFFFFFFFFFFFFFF)
(define SIGN #x8000000000000000)

(define (signed y) (if (>= y SIGN) (- y #x10000000000000000) y))

(define (mix x acc n)
  (if (> n 0)
      (let ([y (signed (bitwise-and (+ (* x 6364136223846793005) 1442695040888963407) M))])
        (mix y (bitwise-xor acc (arithmetic-shift y -29)) (- n 1)))
      (signed (bitwise-and (+ x acc) M))))

(displayln (mix 1 0 STEPS))
