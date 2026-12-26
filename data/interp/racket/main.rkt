#lang racket/base
;; interp: a tree-walking interpreter of a small functional language
;; (numbers, variables, +, -, <, if, one-parameter lambdas, application,
;; LetRec of a function), environments as linked (name, value, next) cells
;; searched by name (string=?), closures capturing them; runs fib 30 and
;; tak 22 16 8 (curried: each partial application a closure).  The AST is
;; a struct per form, taken apart by racket/match; a value is a fixnum or
;; a closure struct.
(require racket/fixnum racket/match)

(struct Num (n))
(struct Var (name))
(struct Add (a b))
(struct Sub (a b))
(struct Lt (a b))
(struct If (c t f))
(struct Lam (p body))
(struct App (f a))
(struct LetRec (name p body rest))

(struct clo (name p body env)) ; name #f unless made by letrec
(struct cell (name v next))

(define (lookup e name)
  (cond
    [(not e) (error 'interp "unbound ~a" name)]
    [(string=? (cell-name e) name) (cell-v e)]
    [else (lookup (cell-next e) name)]))

(define (as-num v) (if (fixnum? v) v (error 'interp "not a number")))

(define (eval e env)
  (match e
    [(Num n) n]
    [(Var name) (lookup env name)]
    [(Add a b) (let ([x (as-num (eval a env))]) (fx+ x (as-num (eval b env))))]
    [(Sub a b) (let ([x (as-num (eval a env))]) (fx- x (as-num (eval b env))))]
    [(Lt a b) (let ([x (as-num (eval a env))]) (if (fx< x (as-num (eval b env))) 1 0))]
    [(If c t f) (if (not (fx= (as-num (eval c env)) 0)) (eval t env) (eval f env))]
    [(Lam p body) (clo #f p body env)]
    [(App f a)
     (define fv (eval f env))
     (define av (eval a env))
     (match fv
       [(clo #f p body cenv) (eval body (cell p av cenv))]
       [(clo name p body cenv) (eval body (cell p av (cell name fv cenv)))]
       [_ (error 'interp "not a function")])]
    [(LetRec name p body rest) (eval rest (cell name (clo name p body env) env))]))

(define (app* f args) (for/fold ([f f]) ([a (in-list args)]) (App f a)))

(define (main)
  (define fib
    (LetRec "fib" "n"
      (If (Lt (Var "n") (Num 2))
          (Var "n")
          (Add (app* (Var "fib") (list (Sub (Var "n") (Num 1))))
               (app* (Var "fib") (list (Sub (Var "n") (Num 2))))))
      (app* (Var "fib") (list (Num 30)))))
  (define tak-body
    (If (Lt (Var "y") (Var "x"))
        (app* (Var "tak")
              (list (app* (Var "tak") (list (Sub (Var "x") (Num 1)) (Var "y") (Var "z")))
                    (app* (Var "tak") (list (Sub (Var "y") (Num 1)) (Var "z") (Var "x")))
                    (app* (Var "tak") (list (Sub (Var "z") (Num 1)) (Var "x") (Var "y")))))
        (Var "z")))
  (define tak
    (LetRec "tak" "x" (Lam "y" (Lam "z" tak-body))
      (app* (Var "tak") (list (Num 22) (Num 16) (Num 8)))))
  (printf "fib ~a\n" (as-num (eval fib #f)))
  (printf "tak ~a\n" (as-num (eval tak #f))))

(main)
