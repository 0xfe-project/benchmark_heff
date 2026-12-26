#lang racket/base
;; http_seq: N GETs of BASE/item/I, one after another, by net/http-client
;; (one http-conn kept alive, HTTP/1.1): the bodies' bytes added up.
;; main BASE N
(require net/http-client net/url racket/port racket/string)

(define (main argv)
  (cond
    [(< (vector-length argv) 2) (displayln "main BASE N") 1]
    [else
     (define u (string->url (vector-ref argv 0)))
     (define prefix (string-append* (for/list ([p (url-path u)] #:unless (equal? (path/param-path p) ""))
                                      (string-append "/" (path/param-path p)))))
     (define n (string->number (vector-ref argv 1)))
     (define hc (http-conn-open (url-host u) #:port (or (url-port u) 80)))
     (define nbytes
       (for/sum ([i (in-range n)])
         (define-values (status headers body)
           (http-conn-sendrecv! hc (format "~a/item/~a" prefix i) #:close? #f))
         (bytes-length (port->bytes body))))
     (http-conn-close! hc)
     (printf "requests ~a bytes ~a\n" n nbytes)
     0]))

(exit (main (current-command-line-arguments)))
