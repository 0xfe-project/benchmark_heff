#lang racket/base
;; nqueens_amb: the N queens' solutions counted with an amb effect written
;; with racket/control's shift and reset (multi-shot composable
;; continuations): `pick` captures the rest of the placement up to the
;; reset and resumes it with each row 1..size, summing what each counts;
;; `fail` drops it and counts 0; a finished placement counts 1.  `place`
;; places the columns before it, picks a row, and checks it against the
;; queens placed so far (a list, the latest first).
(require racket/control)

(define n 13)

(define (pick size)
  (shift k (let loop ([i 1] [acc 0])
             (if (> i size) acc (loop (add1 i) (+ acc (k i)))))))

(define (fail) (shift k 0))

(define (safe queen diag xs)
  (or (null? xs)
      (let ([q (car xs)])
        (and (not (= queen q)) (not (= queen (+ q diag))) (not (= queen (- q diag)))
             (safe queen (add1 diag) (cdr xs))))))

(define (place size column)
  (if (= column 0)
      '()
      (let* ([rest (place size (sub1 column))]
             [next (pick size)])
        (if (safe next 1 rest) (cons next rest) (fail)))))

(define (count size) (reset (begin (place size size) 1)))

(displayln (count n))
