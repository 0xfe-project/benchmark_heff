#lang racket/base
;; persistent_map: a persistent (immutable, path-copying) AVL map from int
;; to int, written here (OCaml Map's algorithm: Racket's immutable hashes
;; are not ordered and its distribution has no persistent ordered map):
;; 300k inserts of MINSTD keys x mod 1M (x = x * 48271 mod 2147483647, from
;; 42), the version kept, then 150k deletes; 300k more keys looked up in
;; both versions.  Prints both sizes, both hit counts and the sum of the
;; last version's values.  Nodes are immutable structs, #f the empty map.
(require racket/fixnum)

(struct node (k v h l r))

(define n 300000)

(define (height t) (if t (node-h t) 0))

(define (mk l k v r) (node k v (fx+ (fxmax (height l) (height r)) 1) l r))

(define (bal l k v r)
  (define hl (height l))
  (define hr (height r))
  (cond
    [(fx> hl (fx+ hr 1))
     (define ll (node-l l))
     (define lr (node-r l))
     (if (fx>= (height ll) (height lr))
         (mk ll (node-k l) (node-v l) (mk lr k v r))
         (mk (mk ll (node-k l) (node-v l) (node-l lr)) (node-k lr) (node-v lr) (mk (node-r lr) k v r)))]
    [(fx> hr (fx+ hl 1))
     (define rl (node-l r))
     (define rr (node-r r))
     (if (fx>= (height rr) (height rl))
         (mk (mk l k v rl) (node-k r) (node-v r) rr)
         (mk (mk l k v (node-l rl)) (node-k rl) (node-v rl) (mk (node-r rl) (node-k r) (node-v r) rr)))]
    [else (mk l k v r)]))

(define (insert t k v)
  (cond
    [(not t) (node k v 1 #f #f)]
    [(fx< k (node-k t)) (bal (insert (node-l t) k v) (node-k t) (node-v t) (node-r t))]
    [(fx> k (node-k t)) (bal (node-l t) (node-k t) (node-v t) (insert (node-r t) k v))]
    [else (node k v (node-h t) (node-l t) (node-r t))]))

(define (remove-min t)
  (if (node-l t) (bal (remove-min (node-l t)) (node-k t) (node-v t) (node-r t)) (node-r t)))

(define (min-node t) (if (node-l t) (min-node (node-l t)) t))

(define (delete t k)
  (cond
    [(not t) t]
    [(fx< k (node-k t)) (bal (delete (node-l t) k) (node-k t) (node-v t) (node-r t))]
    [(fx> k (node-k t)) (bal (node-l t) (node-k t) (node-v t) (delete (node-r t) k))]
    [(not (node-l t)) (node-r t)]
    [(not (node-r t)) (node-l t)]
    [else
     (define m (min-node (node-r t)))
     (bal (node-l t) (node-k m) (node-v m) (remove-min (node-r t)))]))

(define (member? t k)
  (cond
    [(not t) #f]
    [(fx< k (node-k t)) (member? (node-l t) k)]
    [(fx> k (node-k t)) (member? (node-r t) k)]
    [else #t]))

;; (values size sum-of-values)
(define (fold t size sum)
  (if t
      (let-values ([(size sum) (fold (node-l t) (fx+ size 1) (fx+ sum (node-v t)))])
        (fold (node-r t) size sum))
      (values size sum)))

(define (main)
  (define x 42)
  (define (next!) (set! x (fxremainder (fx* x 48271) 2147483647)) x)
  (define v1 (for/fold ([m #f]) ([i (in-range n)]) (insert m (fxremainder (next!) 1000000) i)))
  (define v2 (for/fold ([m v1]) ([_ (in-range (quotient n 2))]) (delete m (fxremainder (next!) 1000000))))
  (define-values (h1 h2)
    (for/fold ([h1 0] [h2 0]) ([_ (in-range n)])
      (define k (fxremainder (next!) 1000000))
      (values (if (member? v1 k) (fx+ h1 1) h1) (if (member? v2 k) (fx+ h2 1) h2))))
  (define-values (s1 _) (fold v1 0 0))
  (define-values (s2 total) (fold v2 0 0))
  (printf "size1 ~a size2 ~a hits1 ~a hits2 ~a sum ~a\n" s1 s2 h1 h2 total))

(main)
