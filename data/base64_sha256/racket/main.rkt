#lang racket/base
;; base64_sha256: input.bin (32 MiB) encoded to Base64 (net/base64's
;; base64-encode, standard, padded, no line breaks) and decoded back
;; (base64-decode), the round trip compared, and the SHA-256 (racket/base's
;; sha256-bytes) of the bytes and of their Base64.
(require net/base64 file/sha1)

(define (main)
  (define s
    (with-handlers ([exn:fail:filesystem? (lambda (e) (displayln "no input.bin") (exit 1))])
      (call-with-input-file "input.bin" (lambda (in) (read-bytes (file-size "input.bin") in)))))
  (define e (base64-encode s #""))
  (define d (base64-decode e))
  (printf "encoded ~a\n" (bytes-length e))
  (printf "roundtrip ~a\n" (if (bytes=? d s) "ok" "differs"))
  (printf "sha256 ~a\n" (bytes->hex-string (sha256-bytes s)))
  (printf "sha256 of base64 ~a\n" (bytes->hex-string (sha256-bytes e))))

(main)
