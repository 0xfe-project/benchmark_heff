#lang racket/base
;; generator: delimited continuations -- each generator a function that
;; yields by capturing its composable continuation up to a prompt and
;; aborting to that prompt with the value; the handler turns that into a
;; lazy stream ((value . resume) or #f at the end, resume reinstating the
;; continuation under a new prompt), the two streams pulled side by side.
(require racket/fixnum)

(define n 80000000)

(define yield-tag (make-continuation-prompt-tag 'yield))

(define (yield v)
  (call-with-composable-continuation
   (lambda (k) (abort-current-continuation yield-tag v k))
   yield-tag))

;; run thunk (which returns #f when the generator is done) into a stream
(define (to-stream thunk)
  (call-with-continuation-prompt
   thunk
   yield-tag
   (lambda (v k) (cons v (lambda () (to-stream (lambda () (k (void)))))))))

(define (squares)
  (for ([i (in-range n)]) (yield (fxremainder (fx* i i) 1000)))
  #f)

(define (randoms)
  (let loop ([k 0] [x 42])
    (cond
      [(fx< k n)
       (define x2 (fxremainder (fx* x 48271) 2147483647))
       (yield (fxremainder x2 1000))
       (loop (fx+ k 1) x2)]
      [else #f])))

(define (main)
  (let loop ([a (to-stream squares)] [b (to-stream randoms)] [sum 0] [above 0])
    (if (and a b)
        (let ([x (car a)] [y (car b)])
          (loop ((cdr a)) ((cdr b)) (fx+ sum (fx* x y)) (if (fx> x y) (fx+ above 1) above)))
        (printf "sum ~a\nabove ~a\n" sum above))))

(main)
