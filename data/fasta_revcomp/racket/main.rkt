#lang racket/base
;; fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
;; ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
;; against cumulative probabilities, lines of 60, written to a byte-string
;; output port), then its reverse-complement (each record's sequence
;; reversed and complemented through a 256-byte table, lines of 60); prints
;; each text's length and Adler-32 (written here: Racket ships none).
(require racket/fixnum racket/flonum)

(define n 1000000)

(define alu
  #"GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA")

(define iub
  '((#\a . 0.27) (#\c . 0.12) (#\g . 0.12) (#\t . 0.27) (#\B . 0.02) (#\D . 0.02) (#\H . 0.02) (#\K . 0.02)
    (#\M . 0.02) (#\N . 0.02) (#\R . 0.02) (#\S . 0.02) (#\V . 0.02) (#\W . 0.02) (#\Y . 0.02)))

(define homo
  '((#\a . 0.3029549426680) (#\c . 0.1979883004921) (#\g . 0.1975473066391) (#\t . 0.3015094502008)))

(define last 42)

(define (random!)
  (set! last (fxmodulo (fx+ (fx* last 3877) 29573) 139968))
  (fl/ (fx->fl last) 139968.0))

(define (repeat out header src count)
  (write-bytes header out)
  (define len (bytes-length src))
  (let loop ([i 0])
    (when (fx< i count)
      (define k (fxmin 60 (fx- count i)))
      (for ([j (in-range i (fx+ i k))])
        (write-byte (bytes-ref src (fxmodulo j len)) out))
      (write-byte 10 out)
      (loop (fx+ i k)))))

(define (randomly out header table count)
  (write-bytes header out)
  (define nt (length table))
  (define codes (for/vector ([p (in-list table)]) (char->integer (car p))))
  (define cum (make-flvector nt))
  (for/fold ([acc 0.0]) ([p (in-list table)] [j (in-naturals)])
    (define a (fl+ acc (cdr p)))
    (flvector-set! cum j a)
    a)
  (let loop ([i 0])
    (when (fx< i count)
      (define k (fxmin 60 (fx- count i)))
      (for ([_ (in-range k)])
        (define r (random!))
        (define j
          (let scan ([j 0])
            (if (and (fx< j (fx- nt 1)) (not (fl< r (flvector-ref cum j)))) (scan (fx+ j 1)) j)))
        (write-byte (vector-ref codes j) out))
      (write-byte 10 out)
      (loop (fx+ i k)))))

(define (adler32 s)
  (define-values (a b)
    (for/fold ([a 1] [b 0]) ([c (in-bytes s)])
      (define a2 (fxremainder (fx+ a c) 65521))
      (values a2 (fxremainder (fx+ b a2) 65521))))
  (fxior (fxlshift b 16) a))

(define comp
  (let ([t (make-bytes 256)])
    (for ([i (in-range 256)]) (bytes-set! t i i))
    (for ([c (in-bytes #"ACBDGHKMNSRUTWVYacbdghkmnsrutwvy")]
          [d (in-bytes #"TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR")])
      (bytes-set! t c d))
    t))

(define (index-of s c from)
  (let loop ([i from]) (if (fx= (bytes-ref s i) c) i (loop (fx+ i 1)))))

(define (revcomp s)
  (define n (bytes-length s))
  (define o (open-output-bytes))
  (define seq (open-output-bytes))
  (let record ([i 0])
    (when (fx< i n)
      (define e (index-of s 10 i))
      (write-bytes s o i (fx+ e 1))
      (let body ([i (fx+ e 1)])
        (cond
          [(and (fx< i n) (not (fx= (bytes-ref s i) 62)))
           (define e (index-of s 10 i))
           (write-bytes s seq i e)
           (body (fx+ e 1))]
          [else
           (define q (get-output-bytes seq #t))
           (let line ([k (bytes-length q)])
             (when (fx> k 0)
               (define m (fxmin 60 k))
               (for ([j (in-range (fx- k 1) (fx- k m 1) -1)])
                 (write-byte (bytes-ref comp (bytes-ref q j)) o))
               (write-byte 10 o)
               (line (fx- k m))))
           (record i)]))))
  (get-output-bytes o #t))

(define (main)
  (define b (open-output-bytes))
  (repeat b #">ONE Homo sapiens alu\n" alu (* 2 n))
  (randomly b #">TWO IUB ambiguity codes\n" iub (* 3 n))
  (randomly b #">THREE Homo sapiens frequency\n" homo (* 5 n))
  (define f (get-output-bytes b #t))
  (define r (revcomp f))
  (printf "fasta ~a ~a\nrevcomp ~a ~a\n" (bytes-length f) (adler32 f) (bytes-length r) (adler32 r)))

(main)
