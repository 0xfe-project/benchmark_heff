#lang racket/base
;; numfmt: 1M integers and 1M floats formatted into one text (a byte-string
;; output port), each on a line (number->string, and real->decimal-string
;; with 6 digits): the integers x - 1073741823, the floats
;; ((x mod 2000001) - 1000000) / 64 with six decimals (each exact in binary
;; and in six decimals, so no rounding is asked of any formatter), x drawn
;; from MINSTD (x = x * 48271 mod 2147483647, from 42), an integer and then
;; a float each step; prints the text's length and byte sum.
(require racket/fixnum racket/flonum)

(define n 1000000)

(define (next x) (fxremainder (fx* x 48271) 2147483647))

(define (main)
  (define out (open-output-bytes))
  (for/fold ([x 42]) ([_ (in-range n)])
    (define x1 (next x))
    (write-string (number->string (fx- x1 1073741823)) out)
    (write-char #\newline out)
    (define x2 (next x1))
    (write-string (real->decimal-string (fl/ (fx->fl (fx- (fxremainder x2 2000001) 1000000)) 64.0) 6) out)
    (write-char #\newline out)
    x2)
  (define s (get-output-bytes out #t))
  (define sum (for/fold ([sum 0]) ([c (in-bytes s)]) (fx+ sum c)))
  (printf "numbers ~a bytes ~a sum ~a\n" (* 2 n) (bytes-length s) sum))

(main)
