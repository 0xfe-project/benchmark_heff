#lang racket/base
;; graph: a random directed graph of 1M nodes and 5M weighted edges (u, v,
;; w drawn from MINSTD, x = x * 48271 mod 2147483647 from 42: u and v
;; x mod V, w x mod 100 + 1; adjacency lists of (v . w) pairs, read in that
;; order), a breadth-first search from node 0 (an fxvector used as the
;; queue: each node enters it once) and Dijkstra's shortest paths from
;; node 0 (data/heap's binary heap of (distance . node) pairs, stale
;; entries skipped).  Prints for each how many nodes it reached, the sum
;; and the largest of their depths or distances.
(require racket/fixnum data/heap)

(define nv 1000000)
(define ne 5000000)

(define (stats a ok?)
  (for/fold ([r 0] [s 0] [m 0]) ([d (in-fxvector a)] #:when (ok? d))
    (values (fx+ r 1) (fx+ s d) (fxmax m d))))

(define (main)
  (define adj (make-vector nv '()))
  (define x 42)
  (define (next!) (set! x (fxremainder (fx* x 48271) 2147483647)) x)
  (for ([_ (in-range ne)])
    (define u (fxremainder (next!) nv))
    (define v (fxremainder (next!) nv))
    (define w (fx+ (fxremainder (next!) 100) 1))
    (vector-set! adj u (cons (cons v w) (vector-ref adj u))))
  (for ([i (in-range nv)]) (vector-set! adj i (reverse (vector-ref adj i))))
  ;; BFS
  (define depth (make-fxvector nv -1))
  (define q (make-fxvector nv))
  (fxvector-set! depth 0 0)
  (fxvector-set! q 0 0)
  (let loop ([head 0] [tail 1])
    (when (fx< head tail)
      (define u (fxvector-ref q head))
      (define du (fx+ (fxvector-ref depth u) 1))
      (loop (fx+ head 1)
            (for/fold ([tail tail]) ([e (in-list (vector-ref adj u))])
              (define v (car e))
              (cond
                [(fx< (fxvector-ref depth v) 0)
                 (fxvector-set! depth v du)
                 (fxvector-set! q tail v)
                 (fx+ tail 1)]
                [else tail])))))
  (let-values ([(r s m) (stats depth (lambda (d) (fx>= d 0)))])
    (printf "bfs reached ~a depthsum ~a maxdepth ~a\n" r s m))
  ;; Dijkstra
  (define inf (most-positive-fixnum))
  (define dist (make-fxvector nv inf))
  (fxvector-set! dist 0 0)
  (define heap (make-heap (lambda (a b) (fx<= (car a) (car b)))))
  (heap-add! heap (cons 0 0))
  (let loop ()
    (when (fx> (heap-count heap) 0)
      (define top (heap-min heap))
      (heap-remove-min! heap)
      (define d (car top))
      (define u (cdr top))
      (when (fx<= d (fxvector-ref dist u))
        (for ([e (in-list (vector-ref adj u))])
          (define v (car e))
          (define nd (fx+ d (cdr e)))
          (when (fx< nd (fxvector-ref dist v))
            (fxvector-set! dist v nd)
            (heap-add! heap (cons nd v)))))
      (loop)))
  (let-values ([(r s m) (stats dist (lambda (d) (not (fx= d inf))))])
    (printf "dijkstra reached ~a distsum ~a maxdist ~a\n" r s m)))

(main)
