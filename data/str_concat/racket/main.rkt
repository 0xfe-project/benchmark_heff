#lang racket/base
;; str_concat: s written to a string output port (number->string and ","
;; per i) and taken out once; fields by substring, consed (last first);
;; t by racket/string's string-join with ";".  Racket strings hold
;; 32-bit characters.
(require racket/fixnum racket/string)

(define n 10000000)

(define (main)
  (define out (open-output-string))
  (for ([i (in-range n)])
    (write-string (number->string (fxremainder (fx* i 7919) 1000003)) out)
    (write-char #\, out))
  (define s (get-output-string out))
  (define len (string-length s))
  (define-values (fields h _)
    (for/fold ([fields '()] [h 0] [start 0]) ([c (in-string s)] [i (in-naturals)])
      (if (char=? c #\,)
          (let ([f (substring s start i)])
            (values (cons f fields)
                    (fxremainder (fx+ (fx+ (fx* h 31) (string-length f)) (char->integer (string-ref f 0))) 1000000007)
                    (fx+ i 1)))
          (values fields h start))))
  (define t (string-join fields ";"))
  (define sample
    (for/fold ([sum 0]) ([i (in-range 0 (string-length t) 1000)])
      (fx+ sum (char->integer (string-ref t i)))))
  (printf "len_s ~a\nfields ~a\nhash ~a\nlen_t ~a\nsample ~a\n" len (length fields) h (string-length t) sample))

(main)
