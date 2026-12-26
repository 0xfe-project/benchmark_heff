#lang racket/base
;; json: input.json parsed by the json library's read-json into a jsexpr
;; (immutable hasheq tables keyed by symbols, lists, exact integers,
;; strings, booleans and 'null), the tree walked (how many objects, arrays,
;; numbers and their sum, strings and their UTF-8 bytes, booleans and
;; nulls), then written back minified by write-json (non-ASCII left as
;; UTF-8) into a byte string, whose length is printed (hasheq tables do not
;; keep key order: the same length).
(require json)

(struct tally (objects arrays numbers sum strings bytes bools nulls) #:mutable)

(define (walk t v)
  (cond
    [(hash? v)
     (set-tally-objects! t (+ (tally-objects t) 1))
     (for ([x (in-hash-values v)]) (walk t x))]
    [(list? v)
     (set-tally-arrays! t (+ (tally-arrays t) 1))
     (for ([x (in-list v)]) (walk t x))]
    [(string? v)
     (set-tally-strings! t (+ (tally-strings t) 1))
     (set-tally-bytes! t (+ (tally-bytes t) (string-utf-8-length v)))]
    [(boolean? v) (set-tally-bools! t (+ (tally-bools t) 1))]
    [(eq? v 'null) (set-tally-nulls! t (+ (tally-nulls t) 1))]
    [else
     (set-tally-numbers! t (+ (tally-numbers t) 1))
     (set-tally-sum! t (+ (tally-sum t) (if (exact-integer? v) v (truncate (inexact->exact v)))))]))

(define (main)
  (define root
    (with-handlers ([exn:fail:filesystem? (lambda (e) (displayln "no input.json") (exit 1))])
      (call-with-input-file "input.json" read-json)))
  (define t (tally 0 0 0 0 0 0 0 0))
  (walk t root)
  (define out (open-output-bytes))
  (write-json root out)
  (printf "objects ~a arrays ~a numbers ~a sum ~a strings ~a bytes ~a bools ~a nulls ~a\n"
          (tally-objects t) (tally-arrays t) (tally-numbers t) (tally-sum t)
          (tally-strings t) (tally-bytes t) (tally-bools t) (tally-nulls t))
  (printf "length ~a\n" (bytes-length (get-output-bytes out #t))))

(main)
