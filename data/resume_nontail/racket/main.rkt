#lang racket/base
;; resume_nontail: delimited continuations.  A loop down from n performs
;; (op i) at each step and answers 10 at 0; op captures the composable
;; continuation up to the run's prompt and aborts to it with x and k; the
;; prompt's handler resumes k under a prompt of its own again (a deep
;; handler), then works on what it gave: (operator x (k (void))).  The
;; resumptions are not in tail position, so they nest n deep.  R runs, at
;; n = N + r mod 7, summed.
(define n 10000)
(define rounds 20000)

(define (operator x y) (modulo (abs (+ (- x (* 503 y)) 37)) 1009))

(define tag (make-continuation-prompt-tag 'op))

(define (op x)
  (call-with-composable-continuation
   (lambda (k) (abort-current-continuation tag x k))
   tag))

(define (handler x k)
  (operator x (call-with-continuation-prompt (lambda () (k (void))) tag handler)))

(define (loop i)
  (if (= i 0)
      10
      (begin (op i) (loop (- i 1)))))

(define (run count) (call-with-continuation-prompt (lambda () (loop count)) tag handler))

(let go ([r 0] [total 0])
  (if (= r rounds)
      (printf "~a\n" total)
      (go (+ r 1) (+ total (run (+ n (modulo r 7)))))))
