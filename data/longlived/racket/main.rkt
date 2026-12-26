#lang racket/base
;; longlived: a heap of many small long-lived objects: 1M records (id, a
;; name string of its own, a score; an immutable struct) live for the whole
;; run in a vector, and 10 passes each replace every record by a new one
;; (the same id and name, the score rehashed) -- 10M records made and
;; dropped while the 1M others live in Chez's older generations.  Prints
;; the count, the names' total length and the scores' sum.
(require racket/fixnum)

(struct rec (id name score))

(define n 1000000)
(define passes 10)

(define (main)
  (define recs (make-vector n #f))
  (for/fold ([x 42]) ([i (in-range n)])
    (define x2 (fxremainder (fx* x 48271) 2147483647))
    (vector-set! recs i (rec i (string-append "item" (number->string i)) (fxremainder x2 1000)))
    x2)
  (for* ([p (in-range passes)] [i (in-range n)])
    (define old (vector-ref recs i))
    (vector-set! recs i (struct-copy rec old [score (fxremainder (fx+ (fx+ (fx* (rec-score old) 31) i) p) 1000003)])))
  (define names (for/fold ([s 0]) ([r (in-vector recs)]) (fx+ s (string-length (rec-name r)))))
  (define sum (for/fold ([s 0]) ([r (in-vector recs)]) (fx+ s (rec-score r))))
  (printf "records ~a names ~a checksum ~a\n" n names sum))

(main)
