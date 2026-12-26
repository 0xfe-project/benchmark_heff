#lang racket/base
;; lru_cache: an LRU cache of C entries from Int keys to a use count,
;; driven by N accesses whose keys come from MINSTD (x = x * 48271 mod
;; 2147483647, from 7): r mod 4 = 0 picks (r / 4) mod 1000000, else
;; (r / 4) mod 100000.  A hit bumps the count and makes the entry the most
;; recently used; a miss evicts the least recently used one when full
;; (evsum += key * count) and inserts the key with count 1.  At the end
;; check = sum over the entries, most recently used first, of
;; (rank + 1) * (key + count), mod P.
;; A mutable hash (make-hasheqv) from key to node over a doubly linked
;; list of mutable structs (head the most recent, tail the least).
(define C 200000)
(define N 10000000)
(define P 1000000007)

(struct node (key [count #:mutable] [prev #:mutable] [next #:mutable]))

(define table (make-hasheqv))
(define head #f) ; most recently used
(define tail #f) ; least recently used

(define (unlink! n)
  (define pr (node-prev n))
  (define nx (node-next n))
  (if pr (set-node-next! pr nx) (set! head nx))
  (if nx (set-node-prev! nx pr) (set! tail pr))
  (set-node-prev! n #f)
  (set-node-next! n #f))

(define (push-front! n)
  (set-node-next! n head)
  (if head (set-node-prev! head n) (set! tail n))
  (set! head n))

(define (main)
  (define-values (hits misses evictions evsum)
    (for/fold ([hits 0] [misses 0] [evictions 0] [evsum 0] [x 7]
               #:result (values hits misses evictions evsum))
              ([i (in-range N)])
      (define r (modulo (* x 48271) 2147483647))
      (define key (if (zero? (modulo r 4))
                      (modulo (quotient r 4) 1000000)
                      (modulo (quotient r 4) 100000)))
      (define n (hash-ref table key #f))
      (cond
        [n
         (set-node-count! n (+ (node-count n) 1))
         (unless (eq? n head)
           (unlink! n)
           (push-front! n))
         (values (+ hits 1) misses evictions evsum r)]
        [else
         (define-values (evictions2 evsum2)
           (if (= (hash-count table) C)
               (let ([old tail])
                 (unlink! old)
                 (hash-remove! table (node-key old))
                 (values (+ evictions 1)
                         (modulo (+ evsum (* (node-key old) (node-count old))) P)))
               (values evictions evsum)))
         (define fresh (node key 1 #f #f))
         (hash-set! table key fresh)
         (push-front! fresh)
         (values hits (+ misses 1) evictions2 evsum2 r)])))
  (define check
    (let walk ([n head] [rank 1] [check 0])
      (if n
          (walk (node-next n) (+ rank 1)
                (modulo (+ check (* rank (+ (node-key n) (node-count n)))) P))
          check)))
  (printf "hits ~a\nmisses ~a\nevictions ~a\nevsum ~a\ncheck ~a\n" hits misses evictions evsum check))

(main)
