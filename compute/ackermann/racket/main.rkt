#lang racket/base
;; ackermann: Ackermann's function A(3, 10) by its plain recursion (deep:
;; some 8000 frames, 44M calls; Racket's continuation grows as needed, no
;; limit to raise).
(require racket/fixnum)

(define (ack m n)
  (cond [(fx= m 0) (fx+ n 1)]
        [(fx= n 0) (ack (fx- m 1) 1)]
        [else (ack (fx- m 1) (ack m (fx- n 1)))]))

(printf "ack(3,10) = ~a\n" (ack 3 10))
