#lang racket/base
(require racket/tcp)

(define size 64)
(define cycle 95)

(define (run host port rounds)
  (define pattern (apply bytes (for/list ([j (in-range (+ cycle size))]) (+ 32 (remainder j cycle)))))
  (define reply (make-bytes size))
  (define-values (in out) (tcp-connect host port))
  (define-values (total checksum)
    (for/fold ([total 0] [checksum 0]) ([i (in-range rounds)])
      (define start (remainder i cycle))
      (write-bytes pattern out start (+ start size))
      (flush-output out)
      (define have (read-bytes! reply in))
      (unless (eqv? have size) (error "connection closed"))
      (values (+ total have) (+ checksum (bytes-ref reply (remainder i size))))))
  (close-output-port out)
  (close-input-port in)
  (printf "rounds ~a bytes ~a sum ~a\n" rounds total checksum))

(module+ main
  (define args (current-command-line-arguments))
  (cond
    [(< (vector-length args) 3) (displayln "main HOST PORT ROUNDS") (exit 1)]
    [else (run (vector-ref args 0) (string->number (vector-ref args 1)) (string->number (vector-ref args 2)))]))
