#lang racket/base
;; cfold: the Perceus paper's cfold benchmark.  An expression tree made by
;; mk(D, 1) (mk(0, v) is Var 1 if v = 0 else Val v; else
;; Add (mk(n-1, v+1)) (mk(n-1, max(v-1, 0)))), evaluated (Var as 0); then
;; reassociated (the sums and products made right-leaning chains), constant
;; folded bottom up, and evaluated again.  Prints both values.  The chains
;; are 2^D long and every pass recurses down them (Racket CS's
;; continuation grows as needed).  Immutable structs matched by
;; racket/match, a new node built wherever the algorithm builds one.
(require racket/match racket/fixnum)

(define d 21)

(struct variable (name) #:authentic)
(struct val (v) #:authentic)
(struct add (l r) #:authentic)
(struct mul (l r) #:authentic)

(define (mk n v)
  (if (fx= n 0)
      (if (fx= v 0) (variable 1) (val v))
      (let ([l (mk (fx- n 1) (fx+ v 1))])
        (add l (mk (fx- n 1) (fxmax (fx- v 1) 0))))))

(define (append-add e0 e3)
  (match e0
    [(add e1 e2) (add e1 (append-add e2 e3))]
    [_ (add e0 e3)]))

(define (append-mul e0 e3)
  (match e0
    [(mul e1 e2) (mul e1 (append-mul e2 e3))]
    [_ (mul e0 e3)]))

(define (reassoc e)
  (match e
    [(add e1 e2) (let ([a (reassoc e1)]) (append-add a (reassoc e2)))]
    [(mul e1 e2) (let ([a (reassoc e1)]) (append-mul a (reassoc e2)))]
    [_ e]))

(define (cfold e)
  (match e
    [(add e1 e2)
     (let* ([a (cfold e1)] [b (cfold e2)])
       (match* (a b)
         [((val x) (val y)) (val (+ x y))]
         [((val x) (add f (val y))) (add (val (+ x y)) f)]
         [((val x) (add (val y) f)) (add (val (+ x y)) f)]
         [(_ _) (add a b)]))]
    [(mul e1 e2)
     (let* ([a (cfold e1)] [b (cfold e2)])
       (match* (a b)
         [((val x) (val y)) (val (* x y))]
         [((val x) (mul f (val y))) (mul (val (* x y)) f)]
         [((val x) (mul (val y) f)) (mul (val (* x y)) f)]
         [(_ _) (mul a b)]))]
    [_ e]))

(define (evaluate e)
  (match e
    [(variable _) 0]
    [(val v) v]
    [(add a b) (+ (evaluate a) (evaluate b))]
    [(mul a b) (* (evaluate a) (evaluate b))]))

(module+ main
  (define e (mk d 1))
  (printf "~a\n" (evaluate e))
  (printf "~a\n" (evaluate (cfold (reassoc e)))))
