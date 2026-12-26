#lang racket/base
;; particles: immutable records (a struct of fixnums) in a list, a new list
;; each step (map), as the heff and OCaml versions do.
(require racket/fixnum)

(struct p (x y vx vy hits))

(define count 1000)
(define steps 400000)

(define (move q)
  (let* ([vy (fx- (p-vy q) 1)]
         [q (p (fx+ (p-x q) (p-vx q)) (fx+ (p-y q) vy) (p-vx q) vy (p-hits q))]
         [q (cond
              [(fx< (p-x q) 0) (p (fx- 0 (p-x q)) (p-y q) (fx- 0 (p-vx q)) (p-vy q) (fx+ (p-hits q) 1))]
              [(fx>= (p-x q) 100000) (p (fx- 199998 (p-x q)) (p-y q) (fx- 0 (p-vx q)) (p-vy q) (fx+ (p-hits q) 1))]
              [else q])])
    (if (fx< (p-y q) 0)
        (p (p-x q) (fx- 0 (p-y q)) (p-vx q) (fxquotient (fx* (fx- 0 (p-vy q)) 9) 10) (fx+ (p-hits q) 1))
        q)))

(define (main)
  (define ps0
    (for/list ([k (in-range count)])
      (p (fxremainder (fx* k 7919) 100000) (fxremainder (fx* k 104729) 100000)
         (fx- (fxremainder k 201) 100) (fx- (fxremainder k 151) 75) 0)))
  (define ps (for/fold ([ps ps0]) ([_ (in-range steps)]) (map move ps)))
  (define s
    (for/fold ([a 0]) ([q (in-list ps)])
      (fx+ a (fx+ (fx+ (fx+ (p-x q) (fx* 3 (p-y q))) (fx* 7 (p-hits q)))
                  (fx+ (fxabs (p-vx q)) (fxabs (p-vy q)))))))
  (printf "check ~a\n" s))

(main)
