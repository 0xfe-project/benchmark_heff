#lang racket/base
;; bigrams: the text read as a string (file->string), split into lines and
;; each line into words at " " (string-split); each word and each pair of
;; consecutive words on a line (a key (string-append a " " b)) counted in a
;; mutable equal?-hash with string keys (hash-update!); the bigram keys
;; sorted by string<? (byte order on ASCII).
(require racket/file racket/string racket/list)

(define P 1000000007)

;; the most frequent key, the smallest of those tied
(define (top counts)
  (for/fold ([bk ""] [bn 0]) ([(k n) (in-hash counts)])
    (if (or (> n bn) (and (= n bn) (string<? k bk))) (values k n) (values bk bn))))

(define (main)
  (define text (file->string "input.txt"))
  (define counts1 (make-hash))
  (define counts2 (make-hash))
  (define-values (words bigrams)
    (for/fold ([words 0] [bigrams 0]) ([line (in-list (string-split text "\n"))])
      (define ws (string-split line " "))
      (for ([w (in-list ws)]) (hash-update! counts1 w add1 0))
      (for ([a (in-list ws)] [b (in-list (if (null? ws) '() (cdr ws)))])
        (hash-update! counts2 (string-append a " " b) add1 0))
      (values (+ words (length ws)) (+ bigrams (max 0 (sub1 (length ws)))))))
  (define keys (sort (hash-keys counts2) string<?))
  (define check
    (for/fold ([sum 0]) ([k (in-list keys)] [r (in-naturals 1)])
      (modulo (+ sum (* r (hash-ref counts2 k))) P)))
  (define-values (tw tn) (top counts1))
  (define-values (tb tbn) (top counts2))
  (printf "words ~a\nbigrams ~a\ndistinct_words ~a\ndistinct_bigrams ~a\n"
          words bigrams (hash-count counts1) (hash-count counts2))
  (printf "top_word ~a ~a\ntop_bigram ~a ~a\ncheck ~a\n" tw tn tb tbn check))

(main)
