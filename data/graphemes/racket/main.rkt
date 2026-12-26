#lang racket/base
;; graphemes: input.txt read as a string (UTF-8), split into lines and words
;; (string-split), each word into grapheme clusters by string-grapheme-span
;; (UAX #29 extended clusters); clusters counted in a mutable equal?-hash
;; keyed by the cluster's string (substring); each word reversed by
;; clusters into a string port, the reversed text hashed char by char:
;; h = (h * 31 + code point) mod 1000000007.
(require racket/file racket/string)

(define P 1000000007)

;; the word's grapheme clusters
(define (clusters w)
  (let loop ([i 0] [acc '()])
    (if (= i (string-length w))
        (reverse acc)
        (let ([n (string-grapheme-span w i)])
          (loop (+ i n) (cons (substring w i (+ i n)) acc))))))

(define (main)
  (define text (file->string "input.txt"))
  (define counts (make-hash))
  (define out (open-output-string))
  (define lines (string-split text "\n"))
  (define-values (words graphemes scalars)
    (for/fold ([words 0] [graphemes 0] [scalars 0]) ([line (in-list lines)])
      (begin0
        (for/fold ([words words] [graphemes graphemes] [scalars scalars])
                  ([w (in-list (string-split line " " #:trim? #f))] [j (in-naturals)])
          (define g (clusters w))
          (for ([c (in-list g)]) (hash-update! counts c add1 0))
          (unless (= j 0) (write-char #\space out))
          (for ([c (in-list (reverse g))]) (write-string c out))
          (values (+ words 1) (+ graphemes (length g)) (+ scalars (string-length w))))
        (write-char #\newline out))))
  (printf "lines ~a\nwords ~a\ngraphemes ~a\nscalars ~a\ndistinct ~a\nmaxcount ~a\nhash ~a\n"
          (length lines) words graphemes scalars (hash-count counts)
          (apply max (hash-values counts))
          (for/fold ([h 0]) ([c (in-string (get-output-string out))])
            (modulo (+ (* h 31) (char->integer c)) P))))

(main)
