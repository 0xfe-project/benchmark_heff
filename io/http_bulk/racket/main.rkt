#lang racket/base
;; http_bulk: M GETs of BASE/blob/SIZE, one after another, by
;; net/http-client (one http-conn kept alive, HTTP/1.1), each body read
;; whole (port->bytes): the bodies' bytes added up, and of each its first,
;; middle and last byte.  main BASE M SIZE
(require net/http-client net/url racket/port racket/string)

(define (main argv)
  (cond
    [(< (vector-length argv) 3) (displayln "main BASE M SIZE") 1]
    [else
     (define u (string->url (vector-ref argv 0)))
     (define prefix (string-append* (for/list ([p (url-path u)] #:unless (equal? (path/param-path p) ""))
                                      (string-append "/" (path/param-path p)))))
     (define m (string->number (vector-ref argv 1)))
     (define size (vector-ref argv 2))
     (define hc (http-conn-open (url-host u) #:port (or (url-port u) 80)))
     (define-values (nbytes sample)
       (for/fold ([nbytes 0] [sample 0]) ([k (in-range m)])
         (define-values (status headers body)
           (http-conn-sendrecv! hc (format "~a/blob/~a" prefix size) #:close? #f))
         (define b (port->bytes body))
         (define len (bytes-length b))
         (values (+ nbytes len)
                 (if (= len 0)
                     sample
                     (+ sample (bytes-ref b 0) (bytes-ref b (quotient len 2)) (bytes-ref b (- len 1)))))))
     (http-conn-close! hc)
     (printf "requests ~a bytes ~a sample ~a\n" m nbytes sample)
     0]))

(exit (main (current-command-line-arguments)))
