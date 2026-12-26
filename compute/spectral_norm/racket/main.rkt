#lang racket/base
;; spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
;; of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
;; each sum over j in order, on flvectors; prints
;; round(sqrt(u.v / v.v) * 1e9).
(require racket/fixnum racket/flonum)

(define N 2500)

(define (a i j) (fl/ 1.0 (fx->fl (fx+ (fxquotient (fx* (fx+ i j) (fx+ (fx+ i j) 1)) 2) (fx+ i 1)))))

(define (av v out)
  (for ([i (in-range N)])
    (flvector-set! out i
                   (let loop ([j 0] [s 0.0])
                     (if (fx< j N) (loop (fx+ j 1) (fl+ s (fl* (a i j) (flvector-ref v j)))) s)))))

(define (atv v out)
  (for ([i (in-range N)])
    (flvector-set! out i
                   (let loop ([j 0] [s 0.0])
                     (if (fx< j N) (loop (fx+ j 1) (fl+ s (fl* (a j i) (flvector-ref v j)))) s)))))

(define (atav v out tmp) (av v tmp) (atv tmp out))

(define u (make-flvector N 1.0))
(define v (make-flvector N 0.0))
(define t (make-flvector N 0.0))
(for ([k (in-range 10)]) (atav u v t) (atav v u t))
(define-values (vbv vv)
  (for/fold ([vbv 0.0] [vv 0.0]) ([x (in-flvector u)] [y (in-flvector v)])
    (values (fl+ vbv (fl* x y)) (fl+ vv (fl* y y)))))
(displayln (fl->exact-integer (flfloor (fl+ (fl* (flsqrt (fl/ vbv vv)) 1000000000.0) 0.5))))
