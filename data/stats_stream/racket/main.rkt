#lang racket/base
;; stats_stream: N MINSTD samples folded into running statistics: an
;; immutable stats struct replaced each sample by struct-copy and threaded
;; through the loop, a vector of immutable catstats structs (each slot set
;; to a struct-copy), a vector histogram, and a ring buffer on a vector for
;; the sliding window.
(require racket/fixnum)

(struct stats (count total sumsq minv maxv run longest lastv))
(struct catstats (n sum maxv))

(define N 100000000)
(define W 1000)
(define P 1000000007)

(define (add s v)
  (define r (if (fx> v (stats-lastv s)) (fx+ (stats-run s) 1) 1))
  (struct-copy stats s
               [count (fx+ (stats-count s) 1)]
               [total (fx+ (stats-total s) v)]
               [sumsq (fxremainder (fx+ (stats-sumsq s) (fx* v v)) P)]
               [minv (fxmin (stats-minv s) v)]
               [maxv (fxmax (stats-maxv s) v)]
               [run r]
               [longest (fxmax (stats-longest s) r)]
               [lastv v]))

(define (add-cat c v)
  (struct-copy catstats c
               [n (fx+ (catstats-n c) 1)]
               [sum (fx+ (catstats-sum c) v)]
               [maxv (fxmax (catstats-maxv c) v)]))

(define (main)
  (define cats (make-vector 16 (catstats 0 0 -1)))
  (define hist (make-vector 100 0))
  (define ring (make-vector W 0))
  (define-values (st wtotal wmax)
    (let loop ([i 0] [x 3] [st (stats 0 0 0 10000 -1 0 0 -1)] [head 0] [len 0] [wsum 0] [wtotal 0] [wmax 0])
      (if (fx= i N)
          (values st wtotal wmax)
          (let* ([x (fxremainder (fx* x 48271) 2147483647)]
                 [v (fxremainder x 10000)]
                 [c (fxremainder (fxquotient x 10000) 16)]
                 [b (fxquotient v 100)])
            (vector-set! cats c (add-cat (vector-ref cats c) v))
            (vector-set! hist b (fx+ (vector-ref hist b) 1))
            (let* ([full? (fx= len W)]
                   [wsum (fx+ (if full? (fx- wsum (vector-ref ring head)) wsum) v)]
                   [len (if full? len (fx+ len 1))])
              (vector-set! ring head v)
              (if (fx= len W)
                  (loop (fx+ i 1) x (add st v) (fxremainder (fx+ head 1) W) len wsum
                        (fxremainder (fx+ wtotal wsum) P) (fxmax wmax wsum))
                  (loop (fx+ i 1) x (add st v) (fxremainder (fx+ head 1) W) len wsum wtotal wmax)))))))
  (define k
    (for/fold ([k 0]) ([cs (in-vector cats)] [c (in-naturals)])
      (modulo (+ k (* (+ c 1) (modulo (+ (catstats-n cs) (modulo (catstats-sum cs) P) (catstats-maxv cs)) P))) P)))
  (define h
    (for/fold ([h 0]) ([cnt (in-vector hist)] [b (in-naturals)])
      (modulo (+ h (* (+ b 1) cnt)) P)))
  (printf "count ~a\ntotal ~a\nsumsq ~a\nmin ~a\nmax ~a\nlongest ~a\ncats ~a\nhist ~a\nwtotal ~a\nwmax ~a\n"
          (stats-count st) (stats-total st) (stats-sumsq st) (stats-minv st) (stats-maxv st)
          (stats-longest st) k h wtotal wmax))

(main)
