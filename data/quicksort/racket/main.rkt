#lang racket/base
;; quicksort: N Ints (x = x * 48271 mod 2147483647 from 5, each x mod 1e9)
;; sorted in place by a hand-written quicksort: median of three, Hoare
;; partition, insertion sort below 16 elements.  Then the first, median and
;; last, the number of distinct values and the sum of (i + 1) * a[i] mod
;; 1e9+7.  A mutable vector (vector-ref / vector-set!), loops as named lets.
(require racket/fixnum)

(define n 5000000)
(define p 1000000007)

(define (swap! a i j)
  (define t (vector-ref a i))
  (vector-set! a i (vector-ref a j))
  (vector-set! a j t))

(define (insertion! a lo hi)
  (for ([k (in-range (fx+ lo 1) (fx+ hi 1))])
    (define v (vector-ref a k))
    (let shift ([m (fx- k 1)])
      (if (and (fx>= m lo) (fx> (vector-ref a m) v))
          (begin (vector-set! a (fx+ m 1) (vector-ref a m)) (shift (fx- m 1)))
          (vector-set! a (fx+ m 1) v)))))

(define (quicksort! a lo hi)
  (if (fx< (fx- hi lo) 16)
      (insertion! a lo hi)
      (let ([mid (fx+ lo (fxquotient (fx- hi lo) 2))])
        (when (fx< (vector-ref a mid) (vector-ref a lo)) (swap! a lo mid))
        (when (fx< (vector-ref a hi) (vector-ref a lo)) (swap! a lo hi))
        (when (fx< (vector-ref a hi) (vector-ref a mid)) (swap! a mid hi))
        (define pivot (vector-ref a mid))
        (define j
          (let loop ([i (fx- lo 1)] [j (fx+ hi 1)])
            (define i* (let up ([i (fx+ i 1)]) (if (fx< (vector-ref a i) pivot) (up (fx+ i 1)) i)))
            (define j* (let down ([j (fx- j 1)]) (if (fx> (vector-ref a j) pivot) (down (fx- j 1)) j)))
            (if (fx>= i* j*)
                j*
                (begin (swap! a i* j*) (loop i* j*)))))
        (quicksort! a lo j)
        (quicksort! a (fx+ j 1) hi))))

(define (main)
  (define x 5)
  (define a (for/vector #:length n ([_ (in-range n)])
              (set! x (fxremainder (fx* x 48271) 2147483647))
              (fxremainder x 1000000000)))
  (quicksort! a 0 (fx- n 1))
  (define distinct
    (for/fold ([d 1]) ([i (in-range 1 n)])
      (if (fx= (vector-ref a i) (vector-ref a (fx- i 1))) d (fx+ d 1))))
  (define check
    (for/fold ([c 0]) ([v (in-vector a)] [i (in-naturals 1)])
      (fxremainder (fx+ c (fx* i v)) p)))
  (printf "n ~a\nfirst ~a\nmedian ~a\nlast ~a\ndistinct ~a\ncheck ~a\n"
          n (vector-ref a 0) (vector-ref a (fxquotient n 2)) (vector-ref a (fx- n 1)) distinct check))

(main)
