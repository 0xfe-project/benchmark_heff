#lang racket/base
;; knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
;; the >THREE sequence (upper-cased) and its k-mers counted in a mutable
;; equal?-hash (each a subbytes) for k = 1, 2, 3, 4, 6, 12, 18; prints the
;; 1-mers and 2-mers by count (then by name) and the counts of five
;; sequences.  (Counts, not the game's percentages: no float to round.)
(require racket/fixnum)

(define (count-kmers seq k)
  (define t (make-hash))
  (for ([i (in-range (fx+ (fx- (bytes-length seq) k) 1))])
    (hash-update! t (subbytes seq i (fx+ i k)) add1 0))
  t)

(define (index-of text b from)
  (let loop ([i from])
    (cond [(fx>= i (bytes-length text)) #f]
          [(fx= (bytes-ref text i) b) i]
          [else (loop (fx+ i 1))])))

(define (main)
  (define text
    (with-handlers ([exn:fail:filesystem? (lambda (e) (displayln "no input.txt") (exit 1))])
      (call-with-input-file "input.txt" (lambda (in) (read-bytes (file-size "input.txt") in)))))
  (define three (car (car (regexp-match-positions #rx#">THREE" text))))
  (define start (fx+ (index-of text 10 three) 1))
  (define stop (or (index-of text 62 start) (bytes-length text)))
  (define out (open-output-bytes))
  (for ([c (in-bytes text start stop)] #:unless (fx= c 10))
    (write-byte (if (and (fx>= c 97) (fx<= c 122)) (fx- c 32) c) out))
  (define seq (get-output-bytes out #t))
  (for ([k (in-list '(1 2))])
    (define sorted
      (sort (hash->list (count-kmers seq k))
            (lambda (a b) (or (> (cdr a) (cdr b)) (and (= (cdr a) (cdr b)) (bytes<? (car a) (car b)))))))
    (for ([p (in-list sorted)]) (printf "~a ~a\n" (car p) (cdr p)))
    (newline))
  (for ([s (in-list '(#"GGT" #"GGTA" #"GGTATT" #"GGTATTTTAATT" #"GGTATTTTAATTTATAGT"))])
    (printf "~a\t~a\n" (hash-ref (count-kmers seq (bytes-length s)) s 0) s)))

(main)
