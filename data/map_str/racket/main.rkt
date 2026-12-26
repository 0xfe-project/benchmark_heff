#lang racket/base
;; map_str: as map_int, but the keys are the strings "k" ^ decimal(x % 2M):
;; data/splay-tree (a mutable splay tree, lookups splay too) ordered by
;; string<? / string=?.
(require racket/fixnum data/splay-tree data/order)

(define n 1000000)

(define (next x) (fxremainder (fx* x 48271) 2147483647))

(define (key y) (string-append "k" (number->string (fxremainder y (* 2 n)))))

(define (main)
  (define m (make-splay-tree (order 'string string? string=? string<?)))
  (define x
    (for/fold ([x 42]) ([i (in-range n)])
      (define y (next x))
      (splay-tree-set! m (key y) i)
      y))
  (define-values (hits total _)
    (for/fold ([hits 0] [total 0] [x x]) ([_ (in-range n)])
      (define y (next x))
      (define f (splay-tree-ref m (key y) #f))
      (if f (values (fx+ hits 1) (fx+ total f) y) (values hits total y))))
  (printf "size ~a\nhits ~a\nsum ~a\n" (splay-tree-count m) hits total))

(main)
