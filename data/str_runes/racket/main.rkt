#lang racket/base
;; str_runes: the input decoded once (bytes->string/utf-8, into a Racket
;; string of 32-bit characters), then its characters iterated (char->integer
;; of each), PASSES times.
(require racket/fixnum)

(define passes 8)

(define (main)
  (define s
    (with-handlers ([exn:fail:filesystem? (lambda (e) (displayln "no input.txt") (exit 1))])
      (bytes->string/utf-8
       (call-with-input-file "input.txt" (lambda (in) (read-bytes (file-size "input.txt") in))))))
  (define-values (n k sum)
    (for*/fold ([n 0] [k 0] [sum 0]) ([_ (in-range passes)] [ch (in-string s)])
      (define c (char->integer ch))
      (if (fx>= c 128)
          (values (fx+ n 1) (fx+ k 1) (fx+ sum c))
          (values (fx+ n 1) k sum))))
  (printf "runes ~a\nnonascii ~a\ncpsum ~a\n" n k sum))

(main)
