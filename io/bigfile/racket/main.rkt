#lang racket/base
;; bigfile: read IN whole, sum its bytes and count newlines, write it to
;; OUT, read OUT back and compare, remove OUT.  main IN OUT
(require racket/fixnum racket/file)

(define (slurp path)
  (with-handlers ([exn:fail:filesystem? (lambda (e) #f)]) (file->bytes path)))

(define (main argv)
  (cond
    [(< (vector-length argv) 2) (displayln "main IN OUT") 1]
    [else
     (define src (vector-ref argv 0))
     (define dst (vector-ref argv 1))
     (define s (slurp src))
     (cond
       [(not s) (printf "cannot read ~a\n" src) 1]
       [else
        (define n (bytes-length s))
        (define-values (sum nl)
          (let loop ([i 0] [sum 0] [nl 0])
            (if (fx= i n)
                (values sum nl)
                (let ([b (bytes-ref s i)])
                  (loop (fx+ i 1) (fx+ sum b) (if (fx= b 10) (fx+ nl 1) nl))))))
        (define ok
          (with-handlers ([exn:fail:filesystem? (lambda (e) #f)])
            (call-with-output-file dst #:exists 'truncate
              (lambda (o) (write-bytes s o)))
            #t))
        (define back (slurp dst))
        (with-handlers ([exn:fail:filesystem? void]) (delete-file dst))
        (cond
          [(not ok) (printf "cannot write ~a\n" dst) 1]
          [else
           (printf "bytes ~a lines ~a sum ~a copy ~a\n" n nl sum
                   (cond [(not back) "unread"] [(bytes=? back s) "ok"] [else "differs"]))
           0])])]))

(exit (main (current-command-line-arguments)))
