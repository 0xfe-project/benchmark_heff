#lang racket/base
;; dynarray: data/gvector (the growable vector that ships with Racket),
;; grown by gvector-add! (no presizing), popped by gvector-remove-last!.
(require data/gvector)

(define n 20000000)

(define (main)
  (define a (make-gvector))
  (for ([i (in-range n)])
    (gvector-add! a (modulo (* i 2654435761) 1000003)))
  (for ([i (in-range 1 (gvector-count a))])
    (gvector-set! a i (modulo (+ (gvector-ref a i) (gvector-ref a (sub1 i))) 1000003)))
  (define x 7)
  (define reads 0)
  (for ([_ (in-range n)])
    (set! x (modulo (* x 48271) 2147483647))
    (set! reads (+ reads (gvector-ref a (modulo x (gvector-count a))))))
  (define popped 0)
  (let loop ()
    (when (> (gvector-count a) (quotient n 2))
      (set! popped (+ popped (gvector-remove-last! a)))
      (loop)))
  (printf "len ~a\nreads ~a\npopped ~a\nlast ~a\n" (gvector-count a) reads popped
          (gvector-ref a (sub1 (gvector-count a)))))

(main)
