// interp: a tree-walking interpreter of a small functional language
// (numbers, variables, +, -, <, if, one-parameter lambdas, application,
// letrec of a function), environments as linked (name, value, next) cells
// searched by name, closures capturing them; runs fib 30 and tak 22 16 8
// (curried: each partial application a closure).  The AST a data type,
// matched; errors thrown with the exn effect.
module main

type expr
  Num(n : int)
  Var(name : string)
  Add(a : expr, b : expr)
  Sub(a : expr, b : expr)
  Lt(a : expr, b : expr)
  If(c : expr, t : expr, f : expr)
  Lam(p : string, body : expr)
  App(f : expr, a : expr)
  LetRec(name : string, p : string, body : expr, rest : expr)

type value
  VInt(n : int)
  Clo(self : maybe<string>, p : string, body : expr, env : env)

type env
  ENil
  Cell(name : string, v : value, next : env)

fun lookup(e : env, name : string) : exn value
  match e
    ENil -> throw("unbound " ++ name)
    Cell(n, v, next) -> if n == name then v else lookup(next, name)

fun num(v : value) : exn int
  match v
    VInt(n) -> n
    Clo -> throw("not a number")

fun eval(e : expr, env : env) : <exn,div> value
  match e
    Num(n) -> VInt(n)
    Var(name) -> lookup(env, name)
    Add(a, b) ->
      val x = num(eval(a, env))
      VInt(x + num(eval(b, env)))
    Sub(a, b) ->
      val x = num(eval(a, env))
      VInt(x - num(eval(b, env)))
    Lt(a, b) ->
      val x = num(eval(a, env))
      VInt(if x < num(eval(b, env)) then 1 else 0)
    If(c, t, f) -> if num(eval(c, env)) != 0 then eval(t, env) else eval(f, env)
    Lam(p, body) -> Clo(Nothing, p, body, env)
    App(f, a) ->
      val fv = eval(f, env)
      val av = eval(a, env)
      match fv
        Clo(Nothing, p, body, cenv) -> eval(body, Cell(p, av, cenv))
        Clo(Just(name), p, body, cenv) -> eval(body, Cell(p, av, Cell(name, fv, cenv)))
        VInt -> throw("not a function")
    LetRec(name, p, body, rest) -> eval(rest, Cell(name, Clo(Just(name), p, body, env), env))

fun app(f : expr, args : list<expr>) : expr
  args.foldl(f, fn(g, a) App(g, a))

pub fun main()
  val fib = LetRec("fib", "n",
      If(Lt(Var("n"), Num(2)), Var("n"),
         Add(app(Var("fib"), [Sub(Var("n"), Num(1))]), app(Var("fib"), [Sub(Var("n"), Num(2))]))),
      app(Var("fib"), [Num(30)]))
  val tak-body = If(Lt(Var("y"), Var("x")),
      app(Var("tak"),
        [ app(Var("tak"), [Sub(Var("x"), Num(1)), Var("y"), Var("z")]),
          app(Var("tak"), [Sub(Var("y"), Num(1)), Var("z"), Var("x")]),
          app(Var("tak"), [Sub(Var("z"), Num(1)), Var("x"), Var("y")]) ]),
      Var("z"))
  val tak = LetRec("tak", "x", Lam("y", Lam("z", tak-body)), app(Var("tak"), [Num(22), Num(16), Num(8)]))
  println("fib " ++ num(eval(fib, ENil)).show)
  println("tak " ++ num(eval(tak, ENil)).show)
