#lang racket/base
;; opt_floats: an optional float (#f or a flonum, Racket's usual "maybe")
;; and an either of an Int64 or a float (left / right structs), made each
;; step and taken apart at once.  The LCG on exact integers wrapped to
;; signed 64 bits by hand (most of its values bignums: fixnums are 61-bit).
(require racket/fixnum racket/flonum racket/math)

(struct left (n))
(struct right (f))

(define steps 50000000)
(define mask (- (arithmetic-shift 1 64) 1))
(define sign (arithmetic-shift 1 63))

(define (next x)
  (- (bitwise-xor (bitwise-and (+ (* x 6364136223846793005) 1442695040888963407) mask) sign) sign))

(define (ratio i)
  (if (fx= (fxremainder i 7) 0) #f (fl/ (fx->fl (fxremainder i 1000)) (fx->fl (fxremainder i 7)))))

(define (pick x i)
  (if (fx= (fxremainder i 3) 0) (left x) (right (fl* (fx->fl (fxremainder i 512)) 0.25))))

(define (or-zero m) (or m 0.0))
(define (nothings n m) (if m n (fx+ n 1)))
(define (lefts acc e) (if (left? e) (bitwise-xor acc (left-n e)) acc))
(define (rights acc e) (if (right? e) (fl+ acc (right-f e)) acc))

(define (main)
  (let loop ([i 0] [x 1] [ints 0] [floats 0.0] [noth 0])
    (if (fx= i steps)
        (printf "check ~a ~a ~a\n" ints (exact-floor floats) noth)
        (let* ([y (next x)] [e (pick y i)] [m (ratio i)])
          (loop (fx+ i 1) y (lefts ints e) (rights (fl+ floats (or-zero m)) e) (nothings noth m))))))

(main)
