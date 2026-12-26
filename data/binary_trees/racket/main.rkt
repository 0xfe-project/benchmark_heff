#lang racket/base
;; binary_trees: a tree is a node struct of two subtrees, a leaf #f; the
;; garbage left to Chez Scheme's generational GC, one thread.
(require racket/fixnum)

(struct node (l r))

(define max-depth 18)

(define (make d)
  (if (fx= d 0)
      (node #f #f)
      (node (make (fx- d 1)) (make (fx- d 1)))))

(define (check t)
  (if t (fx+ 1 (fx+ (check (node-l t)) (check (node-r t)))) 0))

(define (main)
  (printf "stretch tree of depth ~a\t check: ~a\n" (+ max-depth 1) (check (make (+ max-depth 1))))
  (define long-lived (make max-depth))
  (for ([d (in-range 4 (+ max-depth 1) 2)])
    (define iters (arithmetic-shift 1 (+ (- max-depth d) 4)))
    (define c
      (for/fold ([c 0]) ([_ (in-range iters)])
        (fx+ c (check (make d)))))
    (printf "~a\t trees of depth ~a\t check: ~a\n" iters d c))
  (printf "long lived tree of depth ~a\t check: ~a\n" max-depth (check long-lived)))

(main)
