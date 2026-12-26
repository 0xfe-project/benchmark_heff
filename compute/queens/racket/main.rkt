#lang racket/base
;; queens: the N queens' solutions counted by backtracking; the queens placed
;; so far are a cons list (the latest first), each column of a row checked
;; against all of them.
(require racket/fixnum)

(define N 13)

(define (safe? c d qs)
  (or (null? qs)
      (let ([q (car qs)])
        (and (not (fx= c q)) (not (fx= (fx- c q) d)) (not (fx= (fx- q c) d))
             (safe? c (fx+ d 1) (cdr qs))))))

(define (place size row qs)
  (if (fx= row size)
      1
      (let loop ([c 0] [acc 0])
        (if (fx= c size)
            acc
            (loop (fx+ c 1)
                  (if (safe? c 1 qs) (fx+ acc (place size (fx+ row 1) (cons c qs))) acc))))))

(displayln (place N 0 '()))
