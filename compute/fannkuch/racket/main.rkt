#lang racket/base
;; fannkuch: the benchmarks game's fannkuch-redux, sequential: every
;; permutation of 0..N-1 (in the game's order), each one's flips (the
;; prefix up to the first element reversed until it is 0) counted; the
;; checksum (flips added for even permutations, subtracted for odd) and the
;; most flips.  The permutations are fxvectors changed in place.
(require racket/fixnum)

(define N 10)

(define perm (make-fxvector N))
(define perm1 (make-fxvector N))
(define count (make-fxvector N))
(for ([i (in-range N)]) (fxvector-set! perm1 i i))

(define (flips-of)
  (for ([i (in-range N)]) (fxvector-set! perm i (fxvector-ref perm1 i)))
  (let loop ([flips 0])
    (define k (fxvector-ref perm 0))
    (if (fx= k 0)
        flips
        (begin
          (let rev ([i 0] [j k])
            (when (fx< i j)
              (define t (fxvector-ref perm i))
              (fxvector-set! perm i (fxvector-ref perm j))
              (fxvector-set! perm j t)
              (rev (fx+ i 1) (fx- j 1))))
          (loop (fx+ flips 1))))))

(let main ([r N] [maxflips 0] [checksum 0] [permcount 0])
  (let fill ([r r])
    (if (fx= r 1)
        (let* ([flips (flips-of)]
               [maxflips (fxmax maxflips flips)]
               [checksum (if (fx= (fxand permcount 1) 0) (fx+ checksum flips) (fx- checksum flips))])
          (let next ([r 1])
            (if (fx= r N)
                (printf "~a\nPfannkuchen(~a) = ~a\n" checksum N maxflips)
                (let ([perm0 (fxvector-ref perm1 0)])
                  (for ([i (in-range r)]) (fxvector-set! perm1 i (fxvector-ref perm1 (fx+ i 1))))
                  (fxvector-set! perm1 r perm0)
                  (define c (fx- (fxvector-ref count r) 1))
                  (fxvector-set! count r c)
                  (if (fx> c 0)
                      (main r maxflips checksum (fx+ permcount 1))
                      (next (fx+ r 1)))))))
        (begin (fxvector-set! count (fx- r 1) r) (fill (fx- r 1))))))
