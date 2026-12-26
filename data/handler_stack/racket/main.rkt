#lang racket/base
;; handler_stack: three effect handlers stacked, written with delimited
;; continuations (one prompt tag per effect: an operation captures its
;; composable continuation up to its handler's prompt and aborts to it;
;; the handler resumes it under a fresh prompt, so the handlers are deep) --
;; a reader (ask), a writer (tell, summed) and a state (get / put), the
;; writer and the state passing their value along as a function, like
;; OCaml's -- and Racket's own exceptions (raise / with-handlers) for the
;; fourth.
(require racket/fixnum)

(define n 30000000)

(define reader-tag (make-continuation-prompt-tag 'reader))
(define writer-tag (make-continuation-prompt-tag 'writer))
(define state-tag (make-continuation-prompt-tag 'state))

(define (perform tag op arg)
  (call-with-composable-continuation
   (lambda (k) (abort-current-continuation tag op arg k))
   tag))

(define (ask) (perform reader-tag 'ask #f))
(define (tell v) (perform writer-tag 'tell v))
(define (get) (perform state-tag 'get #f))
(define (put s) (perform state-tag 'put s))

(struct thrown (v))

(define (step i)
  (define k (ask))
  (define s (get))
  (define s2 (fxremainder (fx+ (fx* s k) i) 1000003))
  (put s2)
  (when (fx= (fxremainder s2 10) 0) (tell s2))
  (with-handlers ([thrown? (lambda (e) (fx- 0 (fxremainder (thrown-v e) 5)))])
    (if (fx= (fxremainder s2 13) 0) (raise (thrown s2)) 1)))

(define (loop i acc) (if (fx>= i n) acc (loop (fx+ i 1) (fx+ acc (step i)))))

;; reader: resume every ask with v
(define (with-reader v thunk)
  (let run ([thunk thunk])
    (call-with-continuation-prompt
     thunk reader-tag
     (lambda (op arg k) (run (lambda () (k v)))))))

;; writer: the computation (under the prompt) yields a function of the sum
;; told so far; the result is (value . told)
(define (with-writer thunk)
  (define (run thunk)
    (call-with-continuation-prompt
     thunk writer-tag
     (lambda (op v k) (lambda (w) ((run (lambda () (k (void)))) (fx+ w v))))))
  ((run (lambda () (let ([x (thunk)]) (lambda (w) (cons x w))))) 0))

;; state: likewise a function of the state; the result is (value . state)
(define (with-state init thunk)
  (define (run thunk)
    (call-with-continuation-prompt
     thunk state-tag
     (lambda (op arg k)
       (if (eq? op 'get)
           (lambda (s) ((run (lambda () (k s))) s))
           (lambda (_) ((run (lambda () (k (void)))) arg))))))
  ((run (lambda () (let ([x (thunk)]) (lambda (s) (cons x s))))) init))

(define (main)
  (define r
    (with-state 1 (lambda () (with-writer (lambda () (with-reader 7 (lambda () (loop 0 0))))))))
  (printf "acc ~a\nstate ~a\ntold ~a\n" (car (car r)) (cdr r) (cdr (car r))))

(main)
