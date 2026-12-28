#lang racket/base
(require racket/generic)

(define rounds 1000)
(define count 10000)
(define idle-id 0)
(define worker-id 1)
(define handler-a 2)
(define handler-b 3)
(define device-a 4)
(define device-b 5)

(struct packet ([link #:mutable] [dest #:mutable] kind [index #:mutable] letters) #:authentic)

(struct tcb (link id priority [held #:mutable] [waiting #:mutable] [pending #:mutable] [queue #:mutable] task)
  #:authentic)

(struct scheduler ([blocks #:mutable] [current #:mutable] [queued #:mutable] [holds #:mutable]) #:authentic)

(define (append-packet queue p)
  (set-packet-link! p #f)
  (cond
    [queue
     (let loop ([last queue])
       (define next (packet-link last))
       (if next (loop next) (set-packet-link! last p)))
     queue]
    [else p]))

(define (suspend s)
  (define current (scheduler-current s))
  (set-tcb-waiting! current #t)
  current)

(define (hold s)
  (define current (scheduler-current s))
  (set-scheduler-holds! s (add1 (scheduler-holds s)))
  (set-tcb-held! current #t)
  (tcb-link current))

(define (higher s t)
  (define current (scheduler-current s))
  (if (> (tcb-priority t) (tcb-priority current)) t current))

(define (release s id)
  (define t (vector-ref (scheduler-blocks s) id))
  (set-tcb-held! t #f)
  (higher s t))

(define (send s p)
  (define t (vector-ref (scheduler-blocks s) (packet-dest p)))
  (define queue (tcb-queue t))
  (set-scheduler-queued! s (add1 (scheduler-queued s)))
  (set-packet-dest! p (tcb-id (scheduler-current s)))
  (set-tcb-queue! t (append-packet queue p))
  (cond
    [queue (scheduler-current s)]
    [else
     (set-tcb-pending! t #t)
     (higher s t)]))

(define-generics task
  (run task s p)
  (trace task))

(struct idle (seed count) #:mutable
  #:methods gen:task
  [(define (run t s p)
     (define left (sub1 (idle-count t)))
     (define seed (idle-seed t))
     (define half (arithmetic-shift seed -1))
     (set-idle-count! t left)
     (cond
       [(eqv? left 0) (hold s)]
       [(even? seed)
        (set-idle-seed! t half)
        (release s device-a)]
       [else
        (set-idle-seed! t (bitwise-xor half #xD008))
        (release s device-b)]))
   (define (trace t) (idle-seed t))])

(struct worker (target letter) #:mutable
  #:methods gen:task
  [(define (run t s p)
     (cond
       [p
        (define target (if (eqv? (worker-target t) handler-a) handler-b handler-a))
        (set-worker-target! t target)
        (set-packet-dest! p target)
        (set-packet-index! p 0)
        (for ([i (in-range 4)])
          (define letter (add1 (worker-letter t)))
          (define wrapped (if (> letter 26) 1 letter))
          (set-worker-letter! t wrapped)
          (vector-set! (packet-letters p) i wrapped))
        (send s p)]
       [else (suspend s)]))
   (define (trace t) (worker-letter t))])

(struct handler (works datas) #:mutable
  #:methods gen:task
  [(define (run t s p)
     (when p
       (if (eq? (packet-kind p) 'work)
           (set-handler-works! t (append-packet (handler-works t) p))
           (set-handler-datas! t (append-packet (handler-datas t) p))))
     (define work (handler-works t))
     (define data (handler-datas t))
     (cond
       [(and work (eqv? (packet-index work) 4))
        (set-handler-works! t (packet-link work))
        (send s work)]
       [(and work data)
        (define index (packet-index work))
        (set-handler-datas! t (packet-link data))
        (set-packet-index! data (vector-ref (packet-letters work) index))
        (set-packet-index! work (add1 index))
        (send s data)]
       [else (suspend s)]))
   (define (trace t) 0)])

(struct device (kept) #:mutable
  #:methods gen:task
  [(define (run t s p)
     (define kept (device-kept t))
     (cond
       [p
        (set-device-kept! t p)
        (hold s)]
       [kept
        (set-device-kept! t #f)
        (send s kept)]
       [else (suspend s)]))
   (define (trace t) 0)])

(define (packets n dest kind)
  (for/fold ([queue #f]) ([_ (in-range n)])
    (packet queue dest kind 0 (make-vector 4 0))))

(define (schedule s)
  (let loop ([t (scheduler-current s)])
    (when t
      (cond
        [(or (tcb-held t) (and (tcb-waiting t) (not (tcb-pending t)))) (loop (tcb-link t))]
        [else
         (set-scheduler-current! s t)
         (define p (and (tcb-waiting t) (tcb-queue t)))
         (when p
           (define rest (packet-link p))
           (set-tcb-queue! t rest)
           (set-tcb-waiting! t #f)
           (set-tcb-pending! t (and rest #t)))
         (loop (run (tcb-task t) s p))]))))

(define (simulate round)
  (define blocks (make-vector 6 #f))
  (define (add link id queue task)
    (define t (tcb link id (* id 1000) #f (not (eqv? id idle-id)) (and queue #t) queue task))
    (vector-set! blocks id t)
    t)
  (define top
    (for/fold ([link #f])
              ([id (in-naturals)]
               [queue (list #f (packets 2 worker-id 'work) (packets 3 device-a 'data) (packets 3 device-b 'data) #f #f)]
               [task (list (idle 1 count) (worker handler-a (remainder round 26)) (handler #f #f) (handler #f #f) (device #f) (device #f))])
      (add link id queue task)))
  (define s (scheduler blocks top 0 0))
  (schedule s)
  s)

(define-values (queued holds check)
  (for/fold ([queued 0] [holds 0] [check 0]) ([round (in-range rounds)])
    (define s (simulate round))
    (define traced (for/sum ([t (in-vector (scheduler-blocks s))]) (trace (tcb-task t))))
    (values (+ queued (scheduler-queued s))
            (+ holds (scheduler-holds s))
            (remainder (+ (* check 31) traced) 1000000007))))
(printf "queued ~a\nholds ~a\ncheck ~a\n" queued holds check)
