// interp: a tree-walking interpreter of a small functional language
// (numbers, variables, +, -, <, if, one-parameter lambdas, application,
// letrec of a function), environments as linked (name, value, next) cells
// searched by name, closures capturing them; runs fib 30 and tak 22 16 8
// (curried: each partial application a closure).  The AST an indirect
// enum, switched on; cells and closures final classes shared by ARC.
indirect enum Expr {
    case num(Int)
    case v(String)
    case add(Expr, Expr)
    case sub(Expr, Expr)
    case lt(Expr, Expr)
    case iff(Expr, Expr, Expr)
    case lam(String, Expr)
    case app(Expr, Expr)
    case letRec(String, String, Expr, Expr)
}

enum Value {
    case num(Int)
    case clo(Closure)

    var num: Int {
        guard case let .num(n) = self else { fatalError("not a number") }
        return n
    }
}

final class Closure {
    let rec: String?, param: String, body: Expr, env: Cell?
    init(rec: String?, param: String, body: Expr, env: Cell?) {
        self.rec = rec; self.param = param; self.body = body; self.env = env
    }
}

final class Cell {
    let name: String, v: Value, next: Cell?
    init(_ name: String, _ v: Value, _ next: Cell?) { self.name = name; self.v = v; self.next = next }
}

func lookup(_ env: Cell?, _ name: String) -> Value {
    var e = env
    while let c = e {
        if c.name == name { return c.v }
        e = c.next
    }
    fatalError("unbound \(name)")
}

func eval(_ e: Expr, _ env: Cell?) -> Value {
    switch e {
    case let .num(n): return .num(n)
    case let .v(name): return lookup(env, name)
    case let .add(a, b): return .num(eval(a, env).num + eval(b, env).num)
    case let .sub(a, b): return .num(eval(a, env).num - eval(b, env).num)
    case let .lt(a, b): return .num(eval(a, env).num < eval(b, env).num ? 1 : 0)
    case let .iff(c, t, f): return eval(c, env).num != 0 ? eval(t, env) : eval(f, env)
    case let .lam(p, body): return .clo(Closure(rec: nil, param: p, body: body, env: env))
    case let .app(f, a):
        let fv = eval(f, env)
        let av = eval(a, env)
        guard case let .clo(c) = fv else { fatalError("not a function") }
        let inner: Cell
        if let name = c.rec {
            inner = Cell(c.param, av, Cell(name, fv, c.env))
        } else {
            inner = Cell(c.param, av, c.env)
        }
        return eval(c.body, inner)
    case let .letRec(name, p, body, rest):
        let c = Value.clo(Closure(rec: name, param: p, body: body, env: env))
        return eval(rest, Cell(name, c, env))
    }
}

func app(_ f: Expr, _ args: Expr...) -> Expr { args.reduce(f) { .app($0, $1) } }

func main() {
    let fib = Expr.letRec("fib", "n",
        .iff(.lt(.v("n"), .num(2)), .v("n"),
            .add(app(.v("fib"), .sub(.v("n"), .num(1))), app(.v("fib"), .sub(.v("n"), .num(2))))),
        app(.v("fib"), .num(30)))
    let takBody = Expr.iff(.lt(.v("y"), .v("x")),
        app(.v("tak"),
            app(.v("tak"), .sub(.v("x"), .num(1)), .v("y"), .v("z")),
            app(.v("tak"), .sub(.v("y"), .num(1)), .v("z"), .v("x")),
            app(.v("tak"), .sub(.v("z"), .num(1)), .v("x"), .v("y"))),
        .v("z"))
    let tak = Expr.letRec("tak", "x", .lam("y", .lam("z", takBody)), app(.v("tak"), .num(22), .num(16), .num(8)))
    print("fib \(eval(fib, nil).num)")
    print("tak \(eval(tak, nil).num)")
}

main()
