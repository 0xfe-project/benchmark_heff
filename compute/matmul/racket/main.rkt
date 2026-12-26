#lang racket/base
;; matmul: C = A x B, N x N matrices of doubles, the naive O(N^3) product
;; (loops i, k, j over flat row-major flvectors).  A(i,j) = (3i + 5j) % 17
;; - 8, B(i,j) = (7i + 2j) % 13 - 6: small integers, so every sum is exact
;; and any order of the additions gives the same C.  Prints the sum of C
;; and C(N/2, N/3).
(require racket/fixnum racket/flonum)

(define N 1000)

(define a (make-flvector (fx* N N)))
(define b (make-flvector (fx* N N)))
(define c (make-flvector (fx* N N) 0.0))
(for* ([i (in-range N)] [j (in-range N)])
  (flvector-set! a (fx+ (fx* i N) j) (fx->fl (fx- (fxremainder (fx+ (fx* 3 i) (fx* 5 j)) 17) 8)))
  (flvector-set! b (fx+ (fx* i N) j) (fx->fl (fx- (fxremainder (fx+ (fx* 7 i) (fx* 2 j)) 13) 6))))
(for* ([i (in-range N)] [k (in-range N)])
  (define aik (flvector-ref a (fx+ (fx* i N) k)))
  (define ci (fx* i N))
  (define bk (fx* k N))
  (let loop ([j 0])
    (when (fx< j N)
      (flvector-set! c (fx+ ci j) (fl+ (flvector-ref c (fx+ ci j)) (fl* aik (flvector-ref b (fx+ bk j)))))
      (loop (fx+ j 1)))))
(define sum (for/fold ([s 0.0]) ([x (in-flvector c)]) (fl+ s x)))
(printf "sum ~a center ~a\n" (fl->exact-integer sum)
        (fl->exact-integer (flvector-ref c (fx+ (fx* (fxquotient N 2) N) (fxquotient N 3)))))
