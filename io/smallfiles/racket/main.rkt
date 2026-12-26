#lang racket/base
;; smallfiles: N small files made in DIR (file i: "file i\n", i % 50 + 1
;; times), the directory listed (directory-list: sorted), each read back,
;; each removed, and DIR removed.  main DIR N
(require racket/file)

(define-syntax-rule (try e fail) (with-handlers ([exn:fail:filesystem? (lambda (x) fail)]) e))

(define (main argv)
  (cond
    [(< (vector-length argv) 2) (displayln "main DIR N") 1]
    [else
     (define dir (string->path (vector-ref argv 0)))
     (define n (string->number (vector-ref argv 1)))
     (make-directory* dir)
     (define written
       (for/sum ([i (in-range n)])
         (define piece (string->bytes/utf-8 (format "file ~a\n" i)))
         (define content (apply bytes-append (for/list ([k (in-range (+ (modulo i 50) 1))]) piece)))
         (try (begin (call-with-output-file (build-path dir (format "f~a.txt" i)) #:exists 'truncate
                       (lambda (o) (write-bytes content o)))
                     1)
              0)))
     (define names (directory-list dir))
     (define nbytes
       (for/sum ([name (in-list names)])
         (try (bytes-length (file->bytes (build-path dir name))) 0)))
     (define removed
       (for/sum ([name (in-list names)])
         (try (begin (delete-file (build-path dir name)) 1) 0)))
     (delete-directory dir)
     (printf "files ~a listed ~a bytes ~a removed ~a\n" written (length names) nbytes removed)
     0]))

(exit (main (current-command-line-arguments)))
