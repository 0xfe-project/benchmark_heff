#lang racket/base
;; str_words: the input's bytes split into words at ' ' and '\n' (a
;; subbytes per word), counted in a mutable equal?-hash keyed by byte
;; strings, the pairs sorted by bytes<? (byte order).
(require racket/fixnum)

(define (main)
  (define s
    (with-handlers ([exn:fail:filesystem? (lambda (e) (displayln "no input.txt") (exit 1))])
      (call-with-input-file "input.txt" (lambda (in) (read-bytes (file-size "input.txt") in)))))
  (define len (bytes-length s))
  (define counts (make-hash))
  (define words
    (let loop ([i 0] [start 0] [words 0])
      (cond
        [(or (fx= i len) (fx= (bytes-ref s i) 32) (fx= (bytes-ref s i) 10))
         (define words2
           (cond
             [(fx< start i)
              (hash-update! counts (subbytes s start i) add1 0)
              (fx+ words 1)]
             [else words]))
         (if (fx= i len) words2 (loop (fx+ i 1) (fx+ i 1) words2))]
        [else (loop (fx+ i 1) start words)])))
  (define keys (sort (hash->list counts) bytes<? #:key car))
  (define-values (_ best sum)
    (for/fold ([j 0] [best 0] [sum 0]) ([p (in-list keys)])
      (define c (cdr p))
      (values (fx+ j 1) (fxmax best c) (fxremainder (fx+ sum (fx* (fx+ j 1) c)) 1000000007))))
  (printf "words ~a\ndistinct ~a\nmax ~a\ncheck ~a\n" words (length keys) best sum))

(main)
