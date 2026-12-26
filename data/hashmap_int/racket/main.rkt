#lang racket/base
;; hashmap_int: Racket's mutable hash table keyed by eqv? (make-hasheqv),
;; fixnum keys and values.
(define n 4000000)

(define (main)
  (define m (make-hasheqv))
  (define x 42)
  (define (step!) (set! x (modulo (* x 48271) 2147483647)) (modulo x (* 2 n)))
  (for ([i (in-range n)])
    (hash-set! m (step!) i))
  (define size (hash-count m))
  (define hits 0)
  (define sum 0)
  (for ([_ (in-range n)])
    (define v (hash-ref m (step!) #f))
    (when v
      (set! hits (add1 hits))
      (set! sum (+ sum v))))
  (define deleted 0)
  (for ([_ (in-range (quotient n 2))])
    (define k (step!))
    (when (hash-has-key? m k)
      (hash-remove! m k)
      (set! deleted (add1 deleted))))
  (printf "size ~a\nhits ~a\nsum ~a\ndeleted ~a\nleft ~a\n" size hits sum deleted (hash-count m)))

(main)
