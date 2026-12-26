#lang racket/base
;; shapes: immutable structs (circle, rect, tri of flonum fields) in a list,
;; a new list each pass (map), as the heff and OCaml versions do, taken
;; apart by racket/match; every float operation in the same order as the
;; others.
(require racket/fixnum racket/flonum racket/math racket/match)

(struct circle (r))
(struct rect (w h))
(struct tri (a b c))

(define count 1000)
(define passes 100000)
(define pi* 3.141592653589793)

(define (area s)
  (match s
    [(circle r) (fl* (fl* pi* r) r)]
    [(rect w h) (fl* w h)]
    [(tri a b c)
     (define s (fl* (fl+ (fl+ a b) c) 0.5))
     (flsqrt (fl* (fl* (fl* s (fl- s a)) (fl- s b)) (fl- s c)))]))

(define (perimeter s)
  (match s
    [(circle r) (fl* (fl* 2.0 pi*) r)]
    [(rect w h) (fl* 2.0 (fl+ w h))]
    [(tri a b c) (fl+ (fl+ a b) c)]))

(define ((scale f) s)
  (match s
    [(circle r) (circle (fl* r f))]
    [(rect w h) (rect (fl* w f) (fl* h f))]
    [(tri a b c) (tri (fl* a f) (fl* b f) (fl* c f))]))

(define (measure acc ss)
  (for/fold ([acc acc]) ([s (in-list ss)])
    (fl+ (fl+ acc (area s)) (perimeter s))))

(define (start k)
  (case (fxremainder k 3)
    [(0) (circle (fl+ 1.0 (fl* (fx->fl (fxremainder k 17)) 0.25)))]
    [(1) (rect (fl+ 1.0 (fl* (fx->fl (fxremainder k 13)) 0.5)) (fl+ 2.0 (fl* (fx->fl (fxremainder k 7)) 0.25)))]
    [else
     (define t (fl* (fx->fl (fxremainder k 5)) 0.5))
     (tri (fl+ 3.0 t) (fl+ 4.0 t) (fl+ 5.0 t))]))

(define (main)
  (define acc
    (let run ([p 0] [acc 0.0] [ss (for/list ([k (in-range count)]) (start k))])
      (if (fx= p passes)
          acc
          (run (fx+ p 1) (measure acc ss) (map (scale (if (fx= (fxremainder p 2) 0) 1.25 0.8)) ss)))))
  (printf "check ~a\n" (exact-floor acc)))

(main)
