#lang racket/base
;; regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
;; headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
;; matches counted, then the five IUB substitutions made one after another;
;; prints the counts and the three lengths.  Racket's own regexps (byte
;; regexps over byte strings): regexp-match-positions* and
;; regexp-replace*.
(define variants
  '("agggtaaa|tttaccct" "[cgt]gggtaaa|tttaccc[acg]" "a[act]ggtaaa|tttacc[agt]t"
    "ag[act]gtaaa|tttac[agt]ct" "agg[act]taaa|ttta[agt]cct" "aggg[acg]aaa|ttt[cgt]ccct"
    "agggt[cgt]aa|tt[acg]accct" "agggta[cgt]a|t[acg]taccct" "agggtaa[cgt]|[acg]ttaccct"))

(define substs
  '(("tHa[Nt]" . "<4>") ("aND|caN|Ha[DS]|WaS" . "<3>") ("a[NSt]|BY" . "<2>")
    ("<[^>]*>" . "|") ("\\|[^|][^|]*\\|" . "-")))

(define (main)
  (define text
    (with-handlers ([exn:fail:filesystem? (lambda (e) (displayln "no input.txt") (exit 1))])
      (call-with-input-file "input.txt" (lambda (in) (read-bytes (file-size "input.txt") in)))))
  (define seq (regexp-replace* (byte-regexp #">[^\n]*\n|\n") text #""))
  (for ([v (in-list variants)])
    (printf "~a ~a\n" v (length (regexp-match-positions* (byte-regexp (string->bytes/utf-8 v)) seq))))
  (define s
    (for/fold ([s seq]) ([p (in-list substs)])
      (regexp-replace* (byte-regexp (string->bytes/utf-8 (car p))) s (string->bytes/utf-8 (cdr p)))))
  (printf "\n~a\n~a\n~a\n" (bytes-length text) (bytes-length seq) (bytes-length s)))

(main)
