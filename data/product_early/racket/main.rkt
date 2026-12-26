#lang racket/base
;; product_early: delimited control.  The product of a list
;; (N N-1 ... 1 0) (built once) by non-tail recursion, abandoned at the 0:
;; done(0) is an abort-current-continuation to the prompt around the
;; product, whose handler answers v.  R times, each answer plus r summed.
(define n 10000)
(define rounds 10000)

(define tag (make-continuation-prompt-tag 'done))

(define (done v) (abort-current-continuation tag v))

(define (product xs)
  (cond
    [(null? xs) 1]
    [(= (car xs) 0) (done 0)]
    [else (* (car xs) (product (cdr xs)))]))

(define (product-of xs)
  (call-with-continuation-prompt (lambda () (product xs)) tag (lambda (v) v)))

(define xs (let build ([i 0] [acc '()]) (if (> i n) acc (build (+ i 1) (cons i acc)))))

(let go ([r 0] [total 0])
  (if (= r rounds)
      (printf "~a\n" total)
      (go (+ r 1) (+ total (product-of xs) r))))
