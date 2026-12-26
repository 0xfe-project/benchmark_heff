#lang racket/base
;; parsing_dollars: a parser of lines of '$'s reading characters made on
;; demand by a feeder closure over its own i, j (for i in 1..N, a #\newline
;; then i #\$s, then one more #\newline); each line's count emitted to a
;; summing closure; stop aborts to the prompt `catch` installs
;; (call-with-continuation-prompt / abort-current-continuation), a
;; delimited continuation dropping the parse.  read and emit are tail-
;; resumptive, so they are plain calls.
(define N 30000)

(define stop-tag (make-continuation-prompt-tag 'stop))
(define (stop) (abort-current-continuation stop-tag void))

(define (parse read emit)
  (let loop ([a 0])
    (define c (read))
    (cond [(char=? c #\$) (loop (+ a 1))]
          [(char=? c #\newline) (emit a) (loop 0)]
          [else (stop)])))

(define (make-feeder n)
  (define i 0)
  (define j 0)
  (lambda ()
    (cond [(> i n) (stop)]
          [(= j 0) (set! i (+ i 1)) (set! j i) #\newline]
          [else (set! j (- j 1)) #\$])))

(define (catch action)
  (call-with-continuation-prompt action stop-tag (lambda (k) (k))))

(define (main)
  (define total 0)
  (define (emit a) (set! total (+ total a)))
  (define feeder (make-feeder N))
  (catch (lambda () (parse feeder emit)))
  (printf "~a\n" total))

(main)
