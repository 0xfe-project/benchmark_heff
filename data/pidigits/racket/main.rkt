#lang racket/base
;; pidigits: the benchmarks game's pidigits, N = 5000 digits of pi by the
;; unbounded spigot (Gibbons) on Racket's exact integers (bignums); ten
;; digits a line, then a tab, ':' and how many so far.
(define n 5000)

(define (main)
  (define out (open-output-string))
  (let loop ([k 0] [acc 0] [den 1] [num 1] [i 0] [line '()])
    (when (< i n)
      (let* ([k (+ k 1)]
             [k2 (+ (* k 2) 1)]
             [acc (* (+ acc (* num 2)) k2)]
             [den (* den k2)]
             [num (* num k)])
        (if (> num acc)
            (loop k acc den num i line)
            (let-values ([(d r) (quotient/remainder (+ (* num 3) acc) den)])
              (if (>= (+ r num) den)
                  (loop k acc den num i line)
                  (let* ([i (+ i 1)]
                         [line (cons (integer->char (+ 48 d)) line)]
                         [acc (* (- acc (* den d)) 10)]
                         [num (* num 10)])
                    (cond
                      [(or (= (remainder i 10) 0) (= i n))
                       (define s (list->string (reverse line)))
                       (write-string s out)
                       (write-string (make-string (- 10 (string-length s)) #\space) out)
                       (write-string (format "\t:~a\n" i) out)
                       (loop k acc den num i '())]
                      [else (loop k acc den num i line)]))))))))
  (void (write-string (get-output-string out))))

(main)
