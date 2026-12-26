#lang racket/base
;; sort: the library's sort (racket/vector's vector-sort!, a stable merge
;; sort) of 1M ints, 300k strings ("s" and a number, by string<? = byte
;; order here) and 500k records (by key, then id descending), all drawn
;; from one MINSTD stream (x = x * 48271 mod 2147483647, from 42).  Each
;; sorted sequence's checksum: the sum of (rank + 1) * value mod 1e9+7 (a
;; string's value its number, a record's its id).
(require racket/fixnum racket/vector)

(struct rec (key id))

(define m 1000000007)

(define (main)
  (define x 42)
  (define (next!) (set! x (fxremainder (fx* x 48271) 2147483647)) x)
  (define ints (for/vector #:length 1000000 ([_ (in-range 1000000)]) (next!)))
  (define strs (for/vector #:length 300000 ([_ (in-range 300000)]) (string-append "s" (number->string (next!)))))
  (define recs (for/vector #:length 500000 ([i (in-range 500000)]) (rec (fxremainder (next!) 1000) i)))
  (vector-sort! ints fx<)
  (vector-sort! strs string<?)
  (vector-sort! recs (lambda (a b)
                       (if (fx= (rec-key a) (rec-key b))
                           (fx> (rec-id a) (rec-id b))
                           (fx< (rec-key a) (rec-key b)))))
  (define (check f v)
    (for/fold ([c 0]) ([e (in-vector v)] [i (in-naturals 1)])
      (fxremainder (fx+ c (fx* i (f e))) m)))
  (printf "ints ~a\n" (check values ints))
  (printf "strings ~a\n" (check (lambda (s) (string->number (substring s 1))) strs))
  (printf "records ~a\n" (check rec-id recs)))

(main)
