#lang racket/base
;; components: a pipeline of K components of six kinds behind one
;; generic interface (racket/generic gen:component with step), T ticks of
;; a MINSTD value pushed through it.  A struct per kind, its state in
;; mutable fields (Delay's ring a vector); Threshold's on-fire a lambda
;; capturing the one shared mutable stats struct and a, Map's f a lambda
;; capturing a and b.
(require racket/generic)

(define K 1000)
(define T 100000)
(define M 1000003)

(define seed 11)
(define (next!)
  (set! seed (modulo (* seed 48271) 2147483647))
  seed)

(struct stats ([fired #:mutable] [fired-sum #:mutable]))

(define-generics component
  (step component x))

(struct counter ([n #:mutable])
  #:methods gen:component
  [(define (step c x)
     (set-counter-n! c (+ (counter-n c) 1))
     (modulo (+ x (counter-n c)) M))])

(struct scale (a)
  #:methods gen:component
  [(define (step c x) (modulo (* x (scale-a c)) M))])

(struct accumulate ([acc #:mutable])
  #:methods gen:component
  [(define (step c x)
     (set-accumulate-acc! c (modulo (+ (accumulate-acc c) x) M))
     (accumulate-acc c))])

(struct threshold (limit on-fire)
  #:methods gen:component
  [(define (step c x)
     (when (> x (threshold-limit c)) ((threshold-on-fire c) x))
     x)])

(struct delay (ring [pos #:mutable])
  #:methods gen:component
  [(define (step c x)
     (define ring (delay-ring c))
     (define pos (delay-pos c))
     (define out (vector-ref ring pos))
     (vector-set! ring pos x)
     (set-delay-pos! c (modulo (+ pos 1) 4))
     out)])

(struct map-c (f)
  #:methods gen:component
  [(define (step c x) ((map-c-f c) x))])

(define (make st)
  (define r (next!))
  (define a (+ (modulo (quotient r 6) 1000) 1))
  (define b (modulo (quotient r 6000) 1000))
  (case (modulo r 6)
    [(0) (counter 0)]
    [(1) (scale a)]
    [(2) (accumulate 0)]
    [(3) (threshold (* a 1000)
                    (lambda (x)
                      (set-stats-fired! st (+ (stats-fired st) 1))
                      (set-stats-fired-sum! st (modulo (+ (stats-fired-sum st) (* x a)) M))))]
    [(4) (delay (make-vector 4 0) 0)]
    [else (map-c (lambda (v) (modulo (+ (* v a) b) M)))]))

(define (main)
  (define st (stats 0 0))
  (define pipeline (for/list ([j (in-range K)]) (make st)))
  (define total
    (for/fold ([total 0]) ([t (in-range T)])
      (define x (for/fold ([x (modulo (next!) M)]) ([c (in-list pipeline)]) (step c x)))
      (modulo (+ total x) M)))
  (printf "total ~a\nfired ~a\nfiredsum ~a\n" total (stats-fired st) (stats-fired-sum st)))

(main)
