#lang racket/base
;; edit_distance: the Levenshtein distance of two strings of L letters of
;; "acgt" (each letter x % 4 of a MINSTD stream, x = x * 48271 % 2147483647,
;; from 1 and from 2), by the dynamic programming table kept as two rows
;; (fxvectors, swapped each row); the strings are byte strings.
(require racket/fixnum)

(define L 15000)

(define (letters x)
  (define s (make-bytes L))
  (for/fold ([x x]) ([i (in-range L)])
    (define x2 (fxremainder (fx* x 48271) 2147483647))
    (bytes-set! s i (bytes-ref #"acgt" (fxremainder x2 4)))
    x2)
  s)

(define s (letters 1))
(define t (letters 2))

(define (row-loop i prev cur)
  (if (fx> i L)
      (fxvector-ref prev L)
      (let ([si (bytes-ref s (fx- i 1))])
        (fxvector-set! cur 0 i)
        (let loop ([j 1] [left i])
          (when (fx<= j L)
            (let* ([d (fx+ (fxvector-ref prev (fx- j 1))
                           (if (fx= si (bytes-ref t (fx- j 1))) 0 1))]
                   [d (fxmin d (fx+ (fxvector-ref prev j) 1))]
                   [d (fxmin d (fx+ left 1))])
              (fxvector-set! cur j d)
              (loop (fx+ j 1) d))))
        (row-loop (fx+ i 1) cur prev))))

(define prev (make-fxvector (fx+ L 1)))
(for ([j (in-range (fx+ L 1))]) (fxvector-set! prev j j))
(printf "distance ~a\n" (row-loop 1 prev (make-fxvector (fx+ L 1))))
