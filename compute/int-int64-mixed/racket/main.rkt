#lang racket/base
;; int-int64-mixed: an int counter hashed into a 64-bit value (FNV-1a style,
;; h = (h ^ i) * prime), bits of the hash added back to an int sum.  The
;; counter and the sum are fixnums; the hash is an exact integer (a bignum
;; above 2^60) kept as its unsigned 64-bit value, each product masked to 64
;; bits, printed as the signed Int64.
(require racket/fixnum)

(define STEPS 200000000)
(define M #xFFFFFFFFFFFFFFFF)

(define (signed x) (if (bitwise-bit-set? x 63) (- x #x10000000000000000) x))

(let loop ([i 0] [h (bitwise-and -3750763034362895579 M)] [acc 0])
  (if (fx< i STEPS)
      (let ([h (bitwise-and (* (bitwise-xor h i) 1099511628211) M)])
        (loop (fx+ i 1) h
              (fx+ acc (fx+ (bitwise-and (arithmetic-shift h -20) 1023) (fxremainder i 7)))))
      (printf "~a ~a\n" acc (signed h))))
