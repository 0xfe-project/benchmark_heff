# interp: a tree-walking interpreter of a small functional language
# (numbers, variables, +, -, <, if, one-parameter lambdas, application,
# letrec of a function), environments as linked (name, value, next) cells
# searched by name, closures capturing them; runs fib 30 and tak 22 16 8
# (curried: each partial application a closure).  The AST: tuples tagged
# by their first field, taken apart by match.
import sys

sys.setrecursionlimit(100_000)


def lookup(env, name):
    while env is not None:
        n, v, env = env
        if n == name:
            return v
    raise NameError(name)


def ev(e, env):
    match e:
        case ("num", n):
            return n
        case ("var", name):
            return lookup(env, name)
        case ("add", a, b):
            return ev(a, env) + ev(b, env)
        case ("sub", a, b):
            return ev(a, env) - ev(b, env)
        case ("lt", a, b):
            return 1 if ev(a, env) < ev(b, env) else 0
        case ("if", c, t, f):
            return ev(t, env) if ev(c, env) != 0 else ev(f, env)
        case ("lam", p, body):
            return ("closure", p, body, env)
        case ("app", f, a):
            fv = ev(f, env)
            av = ev(a, env)
            if fv[0] == "closure":
                _, p, body, cenv = fv
                return ev(body, (p, av, cenv))
            _, fname, p, body, cenv = fv
            return ev(body, (p, av, (fname, fv, cenv)))
        case ("letrec", fname, p, body, rest):
            return ev(rest, (fname, ("rec", fname, p, body, env), env))
    raise ValueError(e)


def var(n):
    return ("var", n)


def num(n):
    return ("num", n)


def app(f, *args):
    for a in args:
        f = ("app", f, a)
    return f


FIB = ("letrec", "fib", "n",
       ("if", ("lt", var("n"), num(2)), var("n"),
        ("add", app(var("fib"), ("sub", var("n"), num(1))), app(var("fib"), ("sub", var("n"), num(2))))),
       app(var("fib"), num(30)))

TAK_BODY = ("if", ("lt", var("y"), var("x")),
            app(var("tak"),
                app(var("tak"), ("sub", var("x"), num(1)), var("y"), var("z")),
                app(var("tak"), ("sub", var("y"), num(1)), var("z"), var("x")),
                app(var("tak"), ("sub", var("z"), num(1)), var("x"), var("y"))),
            var("z"))

TAK = ("letrec", "tak", "x", ("lam", "y", ("lam", "z", TAK_BODY)), app(var("tak"), num(22), num(16), num(8)))

print(f"fib {ev(FIB, None)}")
print(f"tak {ev(TAK, None)}")
