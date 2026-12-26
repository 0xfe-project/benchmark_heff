#lang racket/base
;; list_pipeline: lists, range / map / filter / foldl, each stage a fresh
;; list.
(require racket/fixnum racket/list)

(define n 1000000)
(define rounds 100)

(define (main)
  (define total
    (for/fold ([total 0]) ([r (in-range rounds)])
      (define xs (range n))
      (define ys (map (lambda (x) (fxremainder (fx+ (fx* x x) r) 1000003)) xs))
      (define zs (filter (lambda (y) (not (fx= (fxremainder y 3) 0))) ys))
      (define ws (map (lambda (z) (fx+ (fx* z 2) 1)) zs))
      (fx+ total (fx+ (foldl fx+ 0 ws) (length zs)))))
  (printf "total ~a\n" total))

(main)
