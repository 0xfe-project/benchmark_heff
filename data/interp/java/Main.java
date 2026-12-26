// interp: a tree-walking interpreter of a small functional language
// (numbers, variables, +, -, <, if, one-parameter lambdas, application,
// letrec of a function), environments as linked (name, value, next) cells
// searched by name, closures capturing them; runs fib 30 and tak 22 16 8
// (curried: each partial application a closure).  The AST: a sealed
// interface of records, taken apart by a pattern-matching switch.
public class Main {
    sealed interface Expr permits Num, Var, Add, Sub, Lt, If, Lam, App, LetRec {}
    record Num(long n) implements Expr {}
    record Var(String name) implements Expr {}
    record Add(Expr a, Expr b) implements Expr {}
    record Sub(Expr a, Expr b) implements Expr {}
    record Lt(Expr a, Expr b) implements Expr {}
    record If(Expr c, Expr t, Expr f) implements Expr {}
    record Lam(String param, Expr body) implements Expr {}
    record App(Expr f, Expr a) implements Expr {}
    record LetRec(String name, String param, Expr body, Expr rest) implements Expr {}

    sealed interface Value permits Int, Clo {}
    record Int(long n) implements Value {}
    record Clo(String rec, String param, Expr body, Env env) implements Value {}
    record Env(String name, Value v, Env next) {}

    static Value lookup(Env e, String name) {
        for (; e != null; e = e.next()) if (e.name().equals(name)) return e.v();
        throw new IllegalStateException("unbound " + name);
    }

    static long num(Value v) { return ((Int) v).n(); }

    static Value eval(Expr e, Env env) {
        return switch (e) {
            case Num x -> new Int(x.n());
            case Var x -> lookup(env, x.name());
            case Add x -> new Int(num(eval(x.a(), env)) + num(eval(x.b(), env)));
            case Sub x -> new Int(num(eval(x.a(), env)) - num(eval(x.b(), env)));
            case Lt x -> new Int(num(eval(x.a(), env)) < num(eval(x.b(), env)) ? 1 : 0);
            case If x -> num(eval(x.c(), env)) != 0 ? eval(x.t(), env) : eval(x.f(), env);
            case Lam x -> new Clo(null, x.param(), x.body(), env);
            case App x -> {
                Clo c = (Clo) eval(x.f(), env);
                Value a = eval(x.a(), env);
                Env inner = c.rec() == null ? new Env(c.param(), a, c.env()) : new Env(c.param(), a, new Env(c.rec(), c, c.env()));
                yield eval(c.body(), inner);
            }
            case LetRec x -> eval(x.rest(), new Env(x.name(), new Clo(x.name(), x.param(), x.body(), env), env));
        };
    }

    static Expr v(String name) { return new Var(name); }
    static Expr n(long k) { return new Num(k); }
    static Expr app(Expr f, Expr... as) { for (Expr a : as) f = new App(f, a); return f; }

    public static void main(String[] args) {
        Expr fib = new LetRec("fib", "n",
            new If(new Lt(v("n"), n(2)), v("n"), new Add(app(v("fib"), new Sub(v("n"), n(1))), app(v("fib"), new Sub(v("n"), n(2))))),
            app(v("fib"), n(30)));
        Expr takBody = new If(new Lt(v("y"), v("x")),
            app(v("tak"),
                app(v("tak"), new Sub(v("x"), n(1)), v("y"), v("z")),
                app(v("tak"), new Sub(v("y"), n(1)), v("z"), v("x")),
                app(v("tak"), new Sub(v("z"), n(1)), v("x"), v("y"))),
            v("z"));
        Expr tak = new LetRec("tak", "x", new Lam("y", new Lam("z", takBody)), app(v("tak"), n(22), n(16), n(8)));
        System.out.println("fib " + num(eval(fib, null)) + "\ntak " + num(eval(tak, null)));
    }
}
