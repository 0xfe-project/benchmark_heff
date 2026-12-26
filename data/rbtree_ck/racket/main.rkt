#lang racket/base
;; rbtree_ck: the Perceus paper's rbtree-ck benchmark.  rbtree's red-black
;; tree (Okasaki's insertion, as Koka's rbtree.kk writes it) from int keys
;; to bools, the keys N-1, N-2, .., 0 inserted in that order (the value of
;; key k is k % 10 == 0), but every FREQ-th tree made (the 0th, the
;; FREQ-th, ..) kept in a list, newest first, so the old versions share
;; nodes with the new ones and cannot be updated in place.  Prints the
;; list's length, then the count of true values in its head (the newest
;; kept) and in its last (the oldest).
;; Immutable structs matched by racket/match ('leaf the leaf), a new node
;; built wherever the algorithm builds one; the kept versions a list.
(require racket/match racket/fixnum)

(define n 1000000)
(define freq 10)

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

;; (tree i made: key k = n-1-i inserted into t; every freq-th kept)
(define (make-aux i t kept)
  (if (fx>= i n)
      kept
      (let* ([k (fx- (fx- n 1) i)]
             [t1 (insert t k (fx= (fxremainder k 10) 0))])
        (make-aux (fx+ i 1) t1 (if (fx= (fxremainder i freq) 0) (cons t1 kept) kept)))))

(define (count t) (fold t 0 (lambda (k v r) (if v (fx+ r 1) r))))

(module+ main
  (define kept (make-aux 0 'leaf '()))
  (printf "~a\n~a\n~a\n" (length kept) (count (car kept)) (count (list-ref kept (- (length kept) 1)))))
