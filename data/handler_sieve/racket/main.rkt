#lang racket/base
;; handler_sieve: delimited continuations, a handler (a prompt) per prime.
;; (primes i n a) asks (prime i): it captures the composable continuation up
;; to the nearest prompt and aborts to it with i and k.  When i is prime it
;; adds i and goes on under one more prompt, whose handler answers #f for a
;; multiple of i and otherwise asks (prime e) itself, of the prompts outside
;; it, then resumes k under its prompt again (a deep handler).  The
;; outermost handler answers #t.  So the prompts stack pi(N) deep, and a
;; query walks them newest first until a divisor.
(define n 40000)

(define tag (make-continuation-prompt-tag 'prime))

(define (prime e)
  (call-with-composable-continuation
   (lambda (k) (abort-current-continuation tag e k))
   tag))

;; run thunk under a handler of prime whose answer to e is (answer e)
(define (handle-with answer thunk)
  (call-with-continuation-prompt
   thunk
   tag
   (lambda (e k)
     (let ([b (answer e)])
       (handle-with answer (lambda () (k b)))))))

(define (primes i count a)
  (cond
    [(>= i count) a]
    [(prime i)
     (handle-with (lambda (e) (and (not (= 0 (remainder e i))) (prime e)))
                  (lambda () (primes (+ i 1) count (+ a i))))]
    [else (primes (+ i 1) count a)]))

(printf "~a\n" (handle-with (lambda (e) #t) (lambda () (primes 2 n 0))))
