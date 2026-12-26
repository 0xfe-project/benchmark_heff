#lang racket/base
;; lines: wc and grep at once, a line at a time (read-bytes-line on the
;; file's buffered input port): each line's words (runs of bytes other than
;; space and tab), and whether "heff" is in it (a byte regexp).  The bytes
;; are the port's position at the end; each newline is the one byte a line
;; read has beyond its content.  main FILE
(require racket/fixnum)

(define (words-in line)
  (define n (bytes-length line))
  (let loop ([i 0] [inw #f] [w 0])
    (if (fx= i n)
        w
        (let ([c (bytes-ref line i)])
          (if (or (fx= c 32) (fx= c 9))
              (loop (fx+ i 1) #f w)
              (loop (fx+ i 1) #t (if inw w (fx+ w 1))))))))

(define (count in)
  (let loop ([content 0] [words 0] [matches 0])
    (define line (read-bytes-line in 'linefeed))
    (if (eof-object? line)
        (let ([bytes (file-position in)])
          (printf "lines ~a words ~a bytes ~a match ~a\n" (- bytes content) words bytes matches))
        (loop (fx+ content (bytes-length line))
              (fx+ words (words-in line))
              (if (regexp-match? #rx#"heff" line) (fx+ matches 1) matches)))))

(define (main argv)
  (cond
    [(< (vector-length argv) 1) (displayln "main FILE") 1]
    [else
     (define path (vector-ref argv 0))
     (define in (with-handlers ([exn:fail:filesystem? (lambda (e) #f)]) (open-input-file path)))
     (cond
       [(not in) (printf "cannot read ~a\n" path) 1]
       [else (count in) (close-input-port in) 0])]))

(exit (main (current-command-line-arguments)))
