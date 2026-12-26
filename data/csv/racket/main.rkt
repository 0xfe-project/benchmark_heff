#lang racket/base
;; csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
;; may be quoted, "" a quote inside) parsed by a hand-written RFC 4180
;; scanner over the bytes (Racket ships no CSV reader), and per city (a
;; mutable equal?-hash keyed by byte strings): rows, the sum of the amounts
;; (in cents), the sum of the quantities and the largest amount; the cities
;; in byte order.
(require racket/fixnum)

(struct city (rows cents qty max) #:mutable)

(define (number b)
  (for/fold ([v 0]) ([c (in-bytes b)])
    (if (fx= c 46) v (fx+ (fx* v 10) (fx- c 48)))))

(define (main)
  (define s
    (with-handlers ([exn:fail:filesystem? (lambda (e) (displayln "no input.csv") (exit 1))])
      (call-with-input-file "input.csv" (lambda (in) (read-bytes (file-size "input.csv") in)))))
  (define n (bytes-length s))
  (define cities (make-hash))
  (define field (make-vector 8 #""))
  (define buf (open-output-bytes))
  (define start
    (let loop ([i 0]) (if (fx= (bytes-ref s i) 10) (fx+ i 1) (loop (fx+ i 1)))))
  ;; one field from i into field[k]; returns the index after its delimiter
  ;; and whether it ended the row
  (define (scan-field i k)
    (cond
      [(fx= (bytes-ref s i) 34)
       (let loop ([i (fx+ i 1)] [st (fx+ i 1)])
         (cond
           [(fx= (bytes-ref s i) 34)
            (write-bytes s buf st i)
            (if (and (fx< (fx+ i 1) n) (fx= (bytes-ref s (fx+ i 1)) 34))
                (begin (write-byte 34 buf) (loop (fx+ i 2) (fx+ i 2)))
                (let ([i (fx+ i 1)])
                  (when (fx< k 8) (vector-set! field k (get-output-bytes buf #t)))
                  (values (fx+ i 1) (or (fx>= i n) (fx= (bytes-ref s i) 10)))))]
           [else (loop (fx+ i 1) st)]))]
      [else
       (let loop ([j i])
         (if (and (fx< j n) (not (fx= (bytes-ref s j) 44)) (not (fx= (bytes-ref s j) 10)))
             (loop (fx+ j 1))
             (begin
               (when (fx< k 8) (vector-set! field k (subbytes s i j)))
               (values (fx+ j 1) (or (fx>= j n) (fx= (bytes-ref s j) 10))))))]))
  (define rows
    (let row-loop ([i start] [rows 0])
      (if (fx>= i n)
          rows
          (let field-loop ([i i] [k 0])
            (define-values (i2 eol) (scan-field i k))
            (if (not eol)
                (field-loop i2 (fx+ k 1))
                (let* ([cents (number (vector-ref field 3))]
                       [qty (number (vector-ref field 4))]
                       [c (hash-ref! cities (vector-ref field 2) (lambda () (city 0 0 0 0)))])
                  (set-city-rows! c (fx+ (city-rows c) 1))
                  (set-city-cents! c (+ (city-cents c) cents))
                  (set-city-qty! c (+ (city-qty c) qty))
                  (when (> cents (city-max c)) (set-city-max! c cents))
                  (row-loop i2 (fx+ rows 1))))))))
  (printf "rows ~a\n" rows)
  (for ([p (in-list (sort (hash->list cities) bytes<? #:key car))])
    (define c (cdr p))
    (printf "~a ~a ~a ~a ~a\n" (car p) (city-rows c) (city-cents c) (city-qty c) (city-max c))))

(main)
