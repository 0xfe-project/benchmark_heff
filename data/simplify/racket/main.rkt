#lang racket/base
;; simplify: random expression trees (constants, x, +, -, *, negation;
;; drawn from MINSTD, x = x * 48271 mod 2147483647 from 42), each one's
;; derivative by x (raw, sharing its subtrees), then that simplified bottom
;; up by rewriting (constant folding mod 1000003, x+0, x*1, x*0, --x); the
;; sizes of the three and the simplified one's value at x = 3 summed over
;; the trees.  Nodes are structs (the variable the symbol x), taken apart
;; by racket/match.
(require racket/fixnum racket/match)

(struct Const (n))
(struct Add (a b))
(struct Sub (a b))
(struct Mul (a b))
(struct Neg (a))

(define m 1000003)
(define trees 3000)
(define depth 14)
(define seed 42)
(define (next!) (set! seed (fxremainder (fx* seed 48271) 2147483647)) seed)

(define (gen d)
  (define x (next!))
  (cond
    [(or (fx= d 0) (fx= (fxremainder x 6) 0))
     (define y (next!))
     (if (fx= (fxremainder y 3) 0) 'x (Const (fxremainder y 10)))]
    [(fx= (fxremainder x 4) 0) (Neg (gen (fx- d 1)))]
    [else
     (define op (fxremainder x 4))
     (define a (gen (fx- d 1)))
     (define b (gen (fx- d 1)))
     (case op [(1) (Add a b)] [(2) (Sub a b)] [else (Mul a b)])]))

(define (deriv e)
  (match e
    [(Const _) (Const 0)]
    ['x (Const 1)]
    [(Add a b) (Add (deriv a) (deriv b))]
    [(Sub a b) (Sub (deriv a) (deriv b))]
    [(Mul a b) (Add (Mul (deriv a) b) (Mul a (deriv b)))]
    [(Neg a) (Neg (deriv a))]))

(define (add a b)
  (match* (a b)
    [((Const x) (Const y)) (Const (fxremainder (fx+ x y) m))]
    [((Const 0) _) b]
    [(_ (Const 0)) a]
    [(_ _) (Add a b)]))

(define (sub a b)
  (match* (a b)
    [((Const x) (Const y)) (Const (fxremainder (fx+ (fxremainder (fx- x y) m) m) m))]
    [(_ (Const 0)) a]
    [(_ _) (Sub a b)]))

(define (mul a b)
  (match* (a b)
    [((Const x) (Const y)) (Const (fxremainder (fx* x y) m))]
    [((Const 0) _) (Const 0)]
    [(_ (Const 0)) (Const 0)]
    [((Const 1) _) b]
    [(_ (Const 1)) a]
    [(_ _) (Mul a b)]))

(define (neg a)
  (match a
    [(Const x) (Const (fxremainder (fx- m x) m))]
    [(Neg y) y]
    [_ (Neg a)]))

(define (simplify e)
  (match e
    [(Add a b) (add (simplify a) (simplify b))]
    [(Sub a b) (sub (simplify a) (simplify b))]
    [(Mul a b) (mul (simplify a) (simplify b))]
    [(Neg a) (neg (simplify a))]
    [_ e]))

(define (size e)
  (match e
    [(or (Add a b) (Sub a b) (Mul a b)) (fx+ 1 (fx+ (size a) (size b)))]
    [(Neg a) (fx+ 1 (size a))]
    [_ 1]))

(define (value e)
  (match e
    [(Const c) c]
    ['x 3]
    [(Add a b) (fxremainder (fx+ (value a) (value b)) m)]
    [(Sub a b) (fxremainder (fx+ (fxremainder (fx- (value a) (value b)) m) m) m)]
    [(Mul a b) (fxremainder (fx* (value a) (value b)) m)]
    [(Neg a) (fxremainder (fx- m (value a)) m)]))

(define (main)
  (define-values (se sd ss ev)
    (for/fold ([se 0] [sd 0] [ss 0] [ev 0]) ([_ (in-range trees)])
      (define e (gen depth))
      (define d (deriv e))
      (define s (simplify d))
      (values (fx+ se (size e)) (fx+ sd (size d)) (fx+ ss (size s)) (fxremainder (fx+ ev (value s)) m))))
  (printf "trees ~a sizes ~a ~a ~a eval ~a\n" trees se sd ss ev))

(main)
