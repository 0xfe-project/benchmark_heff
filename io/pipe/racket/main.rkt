#lang racket/base
;; pipe: stdin to stdout, a line at a time (read-bytes-line, the ports'
;; own buffers, stdout block-buffered): each line as "N\tLINE\n", N its
;; number from 1, LINE with a-z made A-Z (in place, in the fresh byte string
;; read-bytes-line returns).
(require racket/fixnum)

(define in (current-input-port))
(define out (current-output-port))
(file-stream-buffer-mode out 'block)

(let loop ([no 1])
  (define line (read-bytes-line in 'linefeed))
  (unless (eof-object? line)
    (for ([i (in-range (bytes-length line))])
      (define c (bytes-ref line i))
      (when (and (fx>= c 97) (fx<= c 122)) (bytes-set! line i (fx- c 32))))
    (write-string (number->string no) out)
    (write-bytes #"\t" out)
    (write-bytes line out)
    (write-bytes #"\n" out)
    (loop (fx+ no 1))))
(flush-output out)
