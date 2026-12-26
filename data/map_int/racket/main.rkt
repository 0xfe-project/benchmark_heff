#lang racket/base
;; map_int: data/splay-tree, the ordered map that ships with Racket (a
;; mutable splay tree: lookups splay too), keys and values fixnums, ordered
;; by fx</fx=: 1M inserts of key x % 2M (x the MINSTD sequence from 42,
;; value i), then 1M lookups of the next 1M keys.
(require racket/fixnum data/splay-tree data/order)

(define n 1000000)

(define (next x) (fxremainder (fx* x 48271) 2147483647))

(define (main)
  (define m (make-splay-tree (order 'fixnum fixnum? fx= fx<)))
  (define x
    (for/fold ([x 42]) ([i (in-range n)])
      (define y (next x))
      (splay-tree-set! m (fxremainder y (* 2 n)) i)
      y))
  (define-values (hits total _)
    (for/fold ([hits 0] [total 0] [x x]) ([_ (in-range n)])
      (define y (next x))
      (define f (splay-tree-ref m (fxremainder y (* 2 n)) #f))
      (if f (values (fx+ hits 1) (fx+ total f) y) (values hits total y))))
  (printf "size ~a\nhits ~a\nsum ~a\n" (splay-tree-count m) hits total))

(main)
