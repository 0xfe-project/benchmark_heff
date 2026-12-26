#lang racket/base
;; closures: R rounds; each makes K fresh closures (a list of lambdas
;; capturing j and r), threads x through them, composes them into one g
;; (lambdas capturing lambdas) and adds g(r) to the total.
(define K 1000)
(define R 20000)
(define M 1000003)

(define (main)
  (let loop ([r 0] [x 1] [total 0])
    (if (= r R)
        (printf "x ~a\ntotal ~a\n" x total)
        (let* ([fs (for/list ([j (in-range K)])
                     (lambda (v) (modulo (+ (* v (+ (modulo j 7) 1)) j r) M)))]
               [x2 (for/fold ([x x]) ([f (in-list fs)]) (f x))]
               [g (for/fold ([g (lambda (v) v)]) ([f (in-list fs)])
                    (lambda (v) (f (g v))))])
          (loop (+ r 1) x2 (modulo (+ total (g r)) M))))))

(main)
