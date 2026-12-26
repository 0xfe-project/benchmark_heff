#lang racket/base
;; mandelbrot: the escape time of each point of a SIZE x SIZE grid over
;; [-1.5, 0.5] x [-1, 1], at most MAXITER iterations of z = z^2 + c while
;; |z|^2 <= 4, on flonums (doubles, fl ops); prints the sum of the counts.
(require racket/fixnum racket/flonum)

(define SIZE 1600)
(define MAXITER 200)

(define (escape cr ci)
  (let loop ([zr 0.0] [zi 0.0] [tr 0.0] [ti 0.0] [i 0])
    (if (and (fx< i MAXITER) (fl<= (fl+ tr ti) 4.0))
        (let* ([zi (fl+ (fl* (fl* 2.0 zr) zi) ci)]
               [zr (fl+ (fl- tr ti) cr)])
          (loop zr zi (fl* zr zr) (fl* zi zi) (fx+ i 1)))
        i)))

(define fsize (fx->fl SIZE))
(displayln
 (for*/fold ([acc 0]) ([y (in-range SIZE)] [x (in-range SIZE)])
   (define ci (fl- (fl/ (fl* 2.0 (fx->fl y)) fsize) 1.0))
   (define cr (fl- (fl/ (fl* 2.0 (fx->fl x)) fsize) 1.5))
   (fx+ acc (escape cr ci))))
