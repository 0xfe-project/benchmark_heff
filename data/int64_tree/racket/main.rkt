#lang racket/base
;; int64_tree: an immutable unbalanced binary search tree of signed 64-bit
;; keys (exact integers: most of them over the 61-bit fixnum range, so
;; bignums), inserted into by path copying, as the heff and OCaml versions
;; do.  The LCG and the sum wrapped to signed 64 bits by hand.
(require racket/fixnum)

(struct node (l k r))

(define count 1000000)
(define mask (- (arithmetic-shift 1 64) 1))
(define sign (arithmetic-shift 1 63))

(define (wrap64 v) (- (bitwise-xor (bitwise-and v mask) sign) sign))

(define (next x) (wrap64 (+ (* x 6364136223846793005) 1442695040888963407)))

(define (insert k t)
  (cond
    [(not t) (node #f k #f)]
    [(< k (node-k t)) (node (insert k (node-l t)) (node-k t) (node-r t))]
    [(< (node-k t) k) (node (node-l t) (node-k t) (insert k (node-r t)))]
    [else t]))

(define (member? k t)
  (cond
    [(not t) #f]
    [(< k (node-k t)) (member? k (node-l t))]
    [(< (node-k t) k) (member? k (node-r t))]
    [else #t]))

(define (sum acc t)
  (if t (sum (wrap64 (+ (sum acc (node-l t)) (node-k t))) (node-r t)) acc))

(define (main)
  (define t
    (let build ([i 0] [x 1] [t #f])
      (if (fx= i count) t (let ([y (next x)]) (build (fx+ i 1) y (insert y t))))))
  (define (found x0)
    (let loop ([i 0] [x x0] [n 0])
      (if (fx= i count) n (let ([y (next x)]) (loop (fx+ i 1) y (if (member? y t) (fx+ n 1) n))))))
  (define hits (fx+ (found 1) (found 2)))
  (printf "check ~a ~a\n" hits (sum 0 t)))

(main)
