#lang racket/base
(require racket/fixnum)

(define size 1000)
(define rounds 1000)
(define modulus 1000003)

(define required 0)
(define preferred 2)
(define strong-default 3)
(define normal 4)
(define weakest 6)

(struct variable (value constraints determined-by mark walk stay) #:mutable #:authentic)
(define (make-variable value) (variable value '() #f 0 weakest #t))

(struct constraint (strength [direction #:mutable]) #:authentic)
(struct unary constraint (out) #:authentic)
(struct stay-constraint unary () #:authentic)
(struct edit-constraint unary () #:authentic)
(struct binary constraint (first second) #:authentic)
(struct equality binary () #:authentic)
(struct scaling binary (scale offset) #:authentic)

(define (satisfied? c) (and (constraint-direction c) #t))
(define (mark-unsatisfied! c) (set-constraint-direction! c #f))
(define (forward? c) (eq? (constraint-direction c) 'forward))
(define (input c) (if (forward? c) (binary-first c) (binary-second c)))
(define (output c)
  (cond
    [(unary? c) (unary-out c)]
    [(forward? c) (binary-second c)]
    [else (binary-first c)]))

(define (for-each-variable f c)
  (cond
    [(unary? c) (f (unary-out c))]
    [else
     (f (binary-first c))
     (f (binary-second c))
     (when (scaling? c)
       (f (scaling-scale c))
       (f (scaling-offset c)))]))

(define (connect! c)
  (for-each-variable (lambda (v) (set-variable-constraints! v (cons c (variable-constraints v)))) c)
  (mark-unsatisfied! c))

(define (disconnect! c)
  (for-each-variable (lambda (v) (set-variable-constraints! v (remq c (variable-constraints v)))) c)
  (mark-unsatisfied! c))

(define (choose-method! c mark)
  (define (towards direction target)
    (and (fx< (constraint-strength c) (variable-walk target)) direction))
  (define (marked? v) (fx= (variable-mark v) mark))
  (set-constraint-direction!
   c
   (cond
     [(unary? c) (and (not (marked? (unary-out c))) (towards 'forward (unary-out c)))]
     [else
      (define first (binary-first c))
      (define second (binary-second c))
      (cond
        [(marked? first) (and (not (marked? second)) (towards 'forward second))]
        [(or (marked? second) (fx< (variable-walk second) (variable-walk first))) (towards 'backward first)]
        [else (towards 'forward second)])])))

(define (mark-inputs! c mark)
  (when (binary? c)
    (set-variable-mark! (input c) mark)
    (when (scaling? c)
      (set-variable-mark! (scaling-scale c) mark)
      (set-variable-mark! (scaling-offset c) mark))))

(define (inputs-known? c mark)
  (or (unary? c)
      (let ([in (input c)])
        (or (fx= (variable-mark in) mark) (variable-stay in) (not (variable-determined-by in))))))

(define (execute! c)
  (cond
    [(equality? c) (set-variable-value! (output c) (variable-value (input c)))]
    [(scaling? c)
     (define source (binary-first c))
     (define target (binary-second c))
     (define scale (variable-value (scaling-scale c)))
     (define offset (variable-value (scaling-offset c)))
     (if (forward? c)
         (set-variable-value! target (fx+ (fx* (variable-value source) scale) offset))
         (set-variable-value! source (fxquotient (fx- (variable-value target) offset) scale)))]
    [else (void)]))

(define (recalculate! c)
  (define out (output c))
  (define strength (constraint-strength c))
  (cond
    [(unary? c)
     (set-variable-walk! out strength)
     (set-variable-stay! out (stay-constraint? c))]
    [else
     (define in (input c))
     (set-variable-walk! out (fxmax strength (variable-walk in)))
     (set-variable-stay! out
                         (and (variable-stay in)
                              (or (equality? c)
                                  (and (variable-stay (scaling-scale c)) (variable-stay (scaling-offset c))))))])
  (when (variable-stay out) (execute! c)))

(define (with-consumers v todo)
  (define determining (variable-determined-by v))
  (for/fold ([todo todo]) ([c (in-list (variable-constraints v))])
    (if (and (satisfied? c) (not (eq? c determining))) (cons c todo) todo)))

(define (add-propagate! c mark)
  (let loop ([todo (list c)])
    (unless (null? todo)
      (define d (car todo))
      (define out (output d))
      (when (fx= (variable-mark out) mark) (error "cycle encountered"))
      (recalculate! d)
      (loop (with-consumers out (cdr todo))))))

(define (satisfy! c mark)
  (choose-method! c mark)
  (cond
    [(satisfied? c)
     (mark-inputs! c mark)
     (define out (output c))
     (define overridden (variable-determined-by out))
     (when overridden (mark-unsatisfied! overridden))
     (set-variable-determined-by! out c)
     (add-propagate! c mark)
     (set-variable-mark! out mark)
     overridden]
    [(fx= (constraint-strength c) required) (error "could not satisfy a required constraint")]
    [else #f]))

(struct planner (mark) #:mutable #:authentic)

(define (next-mark! p)
  (define mark (fx+ (planner-mark p) 1))
  (set-planner-mark! p mark)
  mark)

(define (incremental-add! p c)
  (define mark (next-mark! p))
  (let loop ([c c])
    (when c (loop (satisfy! c mark)))))

(define (remove-propagate-from! out)
  (set-variable-determined-by! out #f)
  (set-variable-walk! out weakest)
  (set-variable-stay! out #t)
  (let loop ([v out] [unsatisfied '()] [todo '()])
    (define unsatisfied*
      (for/fold ([acc unsatisfied]) ([c (in-list (variable-constraints v))])
        (if (satisfied? c) acc (cons c acc))))
    (define todo* (with-consumers v todo))
    (cond
      [(null? todo*) unsatisfied*]
      [else
       (define c (car todo*))
       (recalculate! c)
       (loop (output c) unsatisfied* (cdr todo*))])))

(define (add! p c)
  (connect! c)
  (incremental-add! p c)
  c)

(define (destroy! p c)
  (cond
    [(satisfied? c)
     (define out (output c))
     (disconnect! c)
     (define unsatisfied (remove-propagate-from! out))
     (for* ([strength (in-range required weakest)]
            [d (in-list unsatisfied)]
            #:when (fx= (constraint-strength d) strength))
       (incremental-add! p d))]
    [else (disconnect! c)]))

(define (extract-plan p edit)
  (define mark (next-mark! p))
  (let loop ([plan '()] [todo (if (and (edit-constraint? edit) (satisfied? edit)) (list edit) '())])
    (cond
      [(null? todo) (reverse plan)]
      [else
       (define c (car todo))
       (define out (output c))
       (cond
         [(and (not (fx= (variable-mark out) mark)) (inputs-known? c mark))
          (set-variable-mark! out mark)
          (loop (cons c plan) (with-consumers out (cdr todo)))]
         [else (loop plan (cdr todo))])])))

(define (execute-plan! plan) (for ([c (in-list plan)]) (execute! c)))
(define (check actual expected)
  (unless (fx= actual expected) (error 'check "expected ~a, got ~a" expected actual)))
(define (mix hash value) (fxmodulo (fx+ (fx* hash 31) value) modulus))

(define (chain-test n round hash)
  (define p (planner 0))
  (define variables (build-vector (+ n 1) (lambda (_) (make-variable 0))))
  (for ([i (in-range n)])
    (add! p (equality required #f (vector-ref variables i) (vector-ref variables (+ i 1)))))
  (define first (vector-ref variables 0))
  (define last (vector-ref variables n))
  (add! p (stay-constraint strong-default #f last))
  (define edit (add! p (edit-constraint preferred #f first)))
  (define plan (extract-plan p edit))
  (define result
    (for/fold ([hash hash]) ([i (in-range 100)])
      (set-variable-value! first (+ i round))
      (execute-plan! plan)
      (check (variable-value last) (+ i round))
      (mix hash (variable-value last))))
  (destroy! p edit)
  result)

(define (change! p v value)
  (define edit (add! p (edit-constraint preferred #f v)))
  (define plan (extract-plan p edit))
  (for ([_ (in-range 10)])
    (set-variable-value! v value)
    (execute-plan! plan))
  (destroy! p edit))

(define (check-all sources targets scale offset hash)
  (for/fold ([hash hash]) ([source (in-vector sources)] [target (in-vector targets)])
    (check (variable-value target) (+ (* (variable-value source) scale) offset))
    (mix hash (variable-value target))))

(define (projection-test n round hash)
  (define p (planner 0))
  (define scale (make-variable 10))
  (define offset (make-variable 1000))
  (define sources (build-vector n make-variable))
  (define targets (build-vector n make-variable))
  (for ([source (in-vector sources)] [target (in-vector targets)])
    (add! p (stay-constraint normal #f source))
    (add! p (scaling required #f source target scale offset)))
  (define source (vector-ref sources (- n 1)))
  (define target (vector-ref targets (- n 1)))
  (change! p source (+ 17 round))
  (check (variable-value target) (+ (* (+ 17 round) 10) 1000))
  (define hash1 (mix hash (variable-value target)))
  (change! p target 1050)
  (check (variable-value source) 5)
  (define hash2 (mix hash1 (variable-value source)))
  (change! p scale 5)
  (define hash3 (check-all sources targets 5 1000 hash2))
  (change! p offset 2000)
  (check-all sources targets 5 2000 hash3))

(define-values (chain projection)
  (for/fold ([chain 0] [projection 0]) ([round (in-range rounds)])
    (values (chain-test size round chain) (projection-test size round projection))))
(printf "chain ~a\nprojection ~a\n" chain projection)
