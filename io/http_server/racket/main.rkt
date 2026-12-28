#lang racket/base
(require json
         net/url
         racket/match
         web-server/http
         web-server/web-server
         (prefix-in lift: web-server/dispatchers/dispatch-lift))

(define greeting "Hello, World!")
(define plaintext 0)
(define items 0)
(define total 0)

(define (answer status message type body)
  (response/full status message (current-seconds) type
                 (list (make-header #"Content-Length" (string->bytes/latin-1 (number->string (bytes-length body)))))
                 (list body)))

(define (counted type body)
  (set! total (+ total (bytes-length body)))
  (answer 200 #"OK" type body))

(define (handle request)
  (match (map path/param-path (url-path (request-uri request)))
    [(list "plaintext")
     (set! plaintext (add1 plaintext))
     (counted #"text/plain" (string->bytes/utf-8 greeting))]
    [(list "json" id)
     (set! items (add1 items))
     (counted #"application/json" (jsexpr->bytes (hasheq 'id (string->number id) 'message greeting)))]
    [(list "quit")
     (printf "plaintext ~a json ~a bytes ~a\n" plaintext items total)
     (flush-output)
     (exit 0)]
    [_ (answer 404 #"Not Found" #"text/plain" #"not found")]))

(module+ main
  (define args (current-command-line-arguments))
  (cond
    [(zero? (vector-length args)) (displayln "main PORT") (exit 1)]
    [else
     (serve #:dispatch (lift:make handle)
            #:listen-ip "127.0.0.1"
            #:port (string->number (vector-ref args 0)))
     (sync never-evt)]))
