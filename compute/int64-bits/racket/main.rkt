#lang racket/base
;; int64-bits: xorshift64 stream, SWAR popcount and bit reversal by hand (no
;; builtins), STEPS values.  Racket's exact integers are unbounded (fixnums
;; are 61 bits, then bignums): every UInt64 is an exact integer, each left
;; shift and product masked back to 64 bits.  Prints the sum of the counts
;; and a hash of the reversals (h = h * 31 ^ reverse(x)).
(require racket/fixnum)

(define STEPS 125000000)
(define M #xFFFFFFFFFFFFFFFF)

(define (shl x k) (bitwise-and (arithmetic-shift x k) M))

(define (xorshift x)
  (let* ([x (bitwise-xor x (shl x 13))]
         [x (bitwise-xor x (arithmetic-shift x -7))])
    (bitwise-xor x (shl x 17))))

(define (popcount x)
  (let* ([a (- x (bitwise-and (arithmetic-shift x -1) #x5555555555555555))]
         [b (+ (bitwise-and a #x3333333333333333)
               (bitwise-and (arithmetic-shift a -2) #x3333333333333333))]
         [c (bitwise-and (+ b (arithmetic-shift b -4)) #x0F0F0F0F0F0F0F0F)])
    (arithmetic-shift (bitwise-and (* c #x0101010101010101) M) -56)))

(define (swap x k m)
  (bitwise-ior (bitwise-and (arithmetic-shift x (- k)) m)
               (arithmetic-shift (bitwise-and x m) k)))

(define (reverse64 x)
  (let* ([x (swap x 1 #x5555555555555555)]
         [x (swap x 2 #x3333333333333333)]
         [x (swap x 4 #x0F0F0F0F0F0F0F0F)]
         [x (swap x 8 #x00FF00FF00FF00FF)]
         [x (swap x 16 #x0000FFFF0000FFFF)])
    (bitwise-ior (arithmetic-shift x -32) (shl x 32))))

(let loop ([n STEPS] [x 88172645463325252] [pop 0] [h 0])
  (if (fx> n 0)
      (let ([x (xorshift x)])
        (loop (fx- n 1) x (fx+ pop (popcount x))
              (bitwise-xor (bitwise-and (* h 31) M) (reverse64 x))))
      (printf "~a ~a\n" pop h)))
