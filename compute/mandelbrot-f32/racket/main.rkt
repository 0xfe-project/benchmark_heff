#lang racket/base
;; mandelbrot-f32: mandelbrot's escape times in single precision over a
;; SIZE x SIZE grid of [-1.5, 0.5] x [-1, 1], at most MAXITER iterations;
;; prints the sum of the iteration counts.  Racket CS has no single-float
;; values: each operation is done on a flonum (double) and rounded to the
;; nearest single by flsingle, which gives the float32 result exactly for
;; + - * / (a double holds the exact single product/sum to round).
(require racket/fixnum racket/flonum)

(define SIZE 1600)
(define MAXITER 200)

(define (escape cr ci)
  (let loop ([zr 0.0] [zi 0.0] [tr 0.0] [ti 0.0] [i 0])
    (if (and (fx< i MAXITER) (fl<= (flsingle (fl+ tr ti)) 4.0))
        (let* ([zi (flsingle (fl+ (flsingle (fl* (fl* 2.0 zr) zi)) ci))]
               [zr (flsingle (fl+ (flsingle (fl- tr ti)) cr))])
          (loop zr zi (flsingle (fl* zr zr)) (flsingle (fl* zi zi)) (fx+ i 1)))
        i)))

(define fsize (fx->fl SIZE))
(define (coord k off) (flsingle (fl- (flsingle (fl/ (fl* 2.0 (fx->fl k)) fsize)) off)))

(displayln
 (for/fold ([acc 0]) ([y (in-range SIZE)])
   (define ci (coord y 1.0))
   (for/fold ([acc acc]) ([x (in-range SIZE)])
     (fx+ acc (escape (coord x 1.5) ci)))))
