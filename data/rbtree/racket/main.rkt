#lang racket/base
;; rbtree: the Perceus paper's rbtree benchmark.  A red-black tree
;; (Okasaki's insertion, as Koka's rbtree.kk writes it: ins with
;; balance-left and balance-right, the root set black when it was red) from
;; fixnum keys to booleans: the keys N-1, N-2, .., 0 inserted in that
;; order, the value of key k being k mod 10 = 0; then the nodes holding #t
;; counted by a fold.  Immutable structs matched by racket/match ('leaf
;; the leaf), a new node built wherever the algorithm builds one.
(require racket/match racket/fixnum)

(define n 4200000)

(struct node (c l k v r) #:authentic)

(define (red? t) (and (node? t) (eq? (node-c t) 'red)))

(define (balance-left l k v r)
  (match l
    [(node _ (node 'red lx kx vx rx) ky vy ry)
     (node 'red (node 'black lx kx vx rx) ky vy (node 'black ry k v r))]
    [(node _ ly ky vy (node 'red lx kx vx rx))
     (node 'red (node 'black ly ky vy lx) kx vx (node 'black rx k v r))]
    [(node _ lx kx vx rx) (node 'black (node 'red lx kx vx rx) k v r)]
    ['leaf 'leaf]))

(define (balance-right l k v r)
  (match r
    [(node _ (node 'red lx kx vx rx) ky vy ry)
     (node 'red (node 'black l k v lx) kx vx (node 'black rx ky vy ry))]
    [(node _ lx kx vx (node 'red ly ky vy ry))
     (node 'red (node 'black l k v lx) kx vx (node 'black ly ky vy ry))]
    [(node _ lx kx vx rx) (node 'black l k v (node 'red lx kx vx rx))]
    ['leaf 'leaf]))

(define (ins t k v)
  (match t
    [(node 'red l kx vx r)
     (cond [(fx< k kx) (node 'red (ins l k v) kx vx r)]
           [(fx= k kx) (node 'red l k v r)]
           [else (node 'red l kx vx (ins r k v))])]
    [(node 'black l kx vx r)
     (cond [(fx< k kx) (if (red? l)
                           (balance-left (ins l k v) kx vx r)
                           (node 'black (ins l k v) kx vx r))]
           [(fx= k kx) (node 'black l k v r)]
           [(red? r) (balance-right l kx vx (ins r k v))]
           [else (node 'black l kx vx (ins r k v))])]
    ['leaf (node 'red 'leaf k v 'leaf)]))

(define (set-black t)
  (match t
    [(node _ l k v r) (node 'black l k v r)]
    [_ t]))

(define (insert t k v)
  (if (red? t) (set-black (ins t k v)) (ins t k v)))

(define (fold t acc f)
  (match t
    [(node _ l k v r) (fold r (f k v (fold l acc f)) f)]
    ['leaf acc]))

;; (the keys m-1, m-2, .., 0 inserted into t)
(define (make-aux m t)
  (if (fx<= m 0)
      t
      (let ([k (fx- m 1)])
        (make-aux k (insert t k (fx= (fxremainder k 10) 0))))))

(define (count t) (fold t 0 (lambda (k v r) (if v (fx+ r 1) r))))

(module+ main
  (printf "~a\n" (count (make-aux n 'leaf))))
