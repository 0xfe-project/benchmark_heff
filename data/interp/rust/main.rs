// interp: a tree-walking interpreter of a small functional language
// (numbers, variables, +, -, <, if, one-parameter lambdas, application,
// letrec of a function), environments as linked (name, value, next) cells
// searched by name, closures capturing them; runs fib 30 and tak 22 16 8
// (curried: each partial application a closure).  The AST an enum,
// matched; cells and closures shared by Rc.
use std::rc::Rc;

enum Expr {
    Num(i64),
    Var(&'static str),
    Add(Box<Expr>, Box<Expr>),
    Sub(Box<Expr>, Box<Expr>),
    Lt(Box<Expr>, Box<Expr>),
    If(Box<Expr>, Box<Expr>, Box<Expr>),
    Lam(&'static str, Rc<Expr>),
    App(Box<Expr>, Box<Expr>),
    LetRec(&'static str, &'static str, Rc<Expr>, Box<Expr>),
}

#[derive(Clone)]
enum Value { Num(i64), Clo(Rc<Closure>) }

struct Closure { rec: Option<&'static str>, param: &'static str, body: Rc<Expr>, env: Env }

type Env = Option<Rc<Cell>>;

struct Cell { name: &'static str, v: Value, next: Env }

impl Value {
    fn num(&self) -> i64 { match self { Value::Num(n) => *n, Value::Clo(_) => panic!("not a number") } }
}

fn lookup(mut e: &Env, name: &str) -> Value {
    while let Some(c) = e {
        if c.name == name { return c.v.clone(); }
        e = &c.next;
    }
    panic!("unbound {}", name)
}

fn cons(name: &'static str, v: Value, next: Env) -> Env { Some(Rc::new(Cell { name, v, next })) }

fn eval(e: &Expr, env: &Env) -> Value {
    match e {
        Expr::Num(n) => Value::Num(*n),
        Expr::Var(name) => lookup(env, name),
        Expr::Add(a, b) => Value::Num(eval(a, env).num() + eval(b, env).num()),
        Expr::Sub(a, b) => Value::Num(eval(a, env).num() - eval(b, env).num()),
        Expr::Lt(a, b) => Value::Num((eval(a, env).num() < eval(b, env).num()) as i64),
        Expr::If(c, t, f) => if eval(c, env).num() != 0 { eval(t, env) } else { eval(f, env) },
        Expr::Lam(p, body) => Value::Clo(Rc::new(Closure { rec: None, param: p, body: body.clone(), env: env.clone() })),
        Expr::App(f, a) => {
            let fv = eval(f, env);
            let av = eval(a, env);
            let Value::Clo(c) = &fv else { panic!("not a function") };
            let inner = match c.rec {
                Some(name) => cons(c.param, av, cons(name, fv.clone(), c.env.clone())),
                None => cons(c.param, av, c.env.clone()),
            };
            eval(&c.body, &inner)
        }
        Expr::LetRec(name, p, body, rest) => {
            let c = Value::Clo(Rc::new(Closure { rec: Some(name), param: p, body: body.clone(), env: env.clone() }));
            eval(rest, &cons(name, c, env.clone()))
        }
    }
}

fn v(name: &'static str) -> Box<Expr> { Box::new(Expr::Var(name)) }
fn n(k: i64) -> Box<Expr> { Box::new(Expr::Num(k)) }
fn sub(a: Box<Expr>, b: Box<Expr>) -> Box<Expr> { Box::new(Expr::Sub(a, b)) }
fn app(f: Box<Expr>, args: Vec<Box<Expr>>) -> Box<Expr> { args.into_iter().fold(f, |f, a| Box::new(Expr::App(f, a))) }

fn main() {
    let fib = Expr::LetRec("fib", "n",
        Rc::new(Expr::If(Box::new(Expr::Lt(v("n"), n(2))), v("n"),
            Box::new(Expr::Add(app(v("fib"), vec![sub(v("n"), n(1))]), app(v("fib"), vec![sub(v("n"), n(2))]))))),
        app(v("fib"), vec![n(30)]));
    let tak_body = Expr::If(Box::new(Expr::Lt(v("y"), v("x"))),
        app(v("tak"), vec![
            app(v("tak"), vec![sub(v("x"), n(1)), v("y"), v("z")]),
            app(v("tak"), vec![sub(v("y"), n(1)), v("z"), v("x")]),
            app(v("tak"), vec![sub(v("z"), n(1)), v("x"), v("y")])]),
        v("z"));
    let tak = Expr::LetRec("tak", "x", Rc::new(Expr::Lam("y", Rc::new(Expr::Lam("z", Rc::new(tak_body))))), app(v("tak"), vec![n(22), n(16), n(8)]));
    println!("fib {}", eval(&fib, &None).num());
    println!("tak {}", eval(&tak, &None).num());
}
