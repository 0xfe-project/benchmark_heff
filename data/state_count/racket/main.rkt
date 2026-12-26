#lang racket/base
;; state_count: an effect handler written with delimited continuations --
;; get and put capture their composable continuation up to the state
;; prompt and abort to it; the deep handler resumes it under a fresh prompt,
;; passing the state along (each operation's continuation a function of
;; the state, like OCaml's).
(require racket/fixnum)

(define n 80000000)

(define state-tag (make-continuation-prompt-tag 'state))

(define (perform op arg)
  (call-with-composable-continuation
   (lambda (k) (abort-current-continuation state-tag op arg k))
   state-tag))

(define (get) (perform 'get #f))
(define (put s) (perform 'put s))

(define (counting i)
  (cond
    [(fx>= i n) (get)]
    [else
     (define s (get))
     (put (fxremainder (fx+ (fx* s 31) i) 1000003))
     (counting (fx+ i 1))]))

(define (run-state thunk init)
  (define (run thunk)
    (call-with-continuation-prompt
     thunk state-tag
     (lambda (op arg k)
       (if (eq? op 'get)
           (lambda (s) ((run (lambda () (k s))) s))
           (lambda (_) ((run (lambda () (k (void)))) arg))))))
  ((run (lambda () (let ([x (thunk)]) (lambda (_) x)))) init))

(printf "state ~a\n" (run-state (lambda () (counting 0)) 1))
