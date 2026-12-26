#lang racket/base
;; exn_loop: Racket's own exceptions: validate raises a failure struct
;; (carrying the code) when i % 3 == 0, the caller catches it with
;; with-handlers.
(require racket/fixnum)

(struct failure (code))

(define n 200000000)

(define (validate i)
  (if (fx= (fxremainder i 3) 0)
      (raise (failure (fxremainder i 7)))
      (fxremainder i 1000)))

(define (main)
  (define acc
    (for/fold ([acc 0]) ([i (in-range n)])
      (define v
        (with-handlers ([failure? (lambda (e) (fx- 0 (failure-code e)))])
          (validate i)))
      (fx+ acc v)))
  (printf "sum ~a\n" acc))

(main)
