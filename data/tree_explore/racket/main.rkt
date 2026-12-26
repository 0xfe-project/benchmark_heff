#lang racket/base
;; tree_explore: every root-to-leaf path of a tree of depth N (its subtrees
;; shared, make(n) = (node t n t) with t = make(n-1)) explored with a
;; choose effect written with racket/control's shift and reset (multi-shot
;; composable continuations): choose captures the rest of the walk up to
;; the reset and resumes it with #t, then #f, appending the two lists.  The
;; state is a mutable variable outside the reset, so it is not restored
;; between the branches: at each node it becomes operator(s, v); a leaf
;; gives it, and each node gives operator(v, what its subtree gave).  10
;; rounds, each starting from the maximum of the last one's paths.
(require racket/control)

(define n 21)

(struct node (l v r))   ; #f is a Leaf

(define (operator x y) (modulo (abs (+ (- x (* 503 y)) 37)) 1009))

(define (make k)
  (if (= k 0) #f (let ([t (make (sub1 k))]) (node t k t))))

(define state 0)

(define (choose) (shift k (append (k #t) (k #f))))

(define (explore t)
  (if (not t)
      state
      (let* ([b (choose)]
             [v (node-v t)])
        (set! state (operator state v))
        (operator v (explore (if b (node-l t) (node-r t)))))))

(define (paths t) (reset (list (explore t))))

(define tree (make n))
(for ([i (in-range 10)])
  (set! state (let ([xs (paths tree)]) (for/fold ([m (car xs)]) ([x (in-list (cdr xs))]) (max m x)))))
(displayln state)
