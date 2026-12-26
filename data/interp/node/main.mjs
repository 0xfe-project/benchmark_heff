// interp: a tree-walking interpreter of a small functional language
// (numbers, variables, +, -, <, if, one-parameter lambdas, application,
// letrec of a function), environments as linked {name, v, next} cells
// searched by name, closures capturing them; runs fib 30 and tak 22 16 8
// (curried: each partial application a closure).  The AST: objects tagged
// by `t`, taken apart by a switch.
function lookup(env, name) {
  for (; env !== null; env = env.next) if (env.name === name) return env.v;
  throw new Error("unbound " + name);
}

function ev(e, env) {
  switch (e.t) {
    case "num": return e.n;
    case "var": return lookup(env, e.name);
    case "add": return ev(e.a, env) + ev(e.b, env);
    case "sub": return ev(e.a, env) - ev(e.b, env);
    case "lt": return ev(e.a, env) < ev(e.b, env) ? 1 : 0;
    case "if": return ev(e.c, env) !== 0 ? ev(e.a, env) : ev(e.b, env);
    case "lam": return { rec: null, param: e.param, body: e.body, env };
    case "app": {
      const f = ev(e.f, env), a = ev(e.a, env);
      const inner = f.rec === null
        ? { name: f.param, v: a, next: f.env }
        : { name: f.param, v: a, next: { name: f.rec, v: f, next: f.env } };
      return ev(f.body, inner);
    }
    case "letrec": {
      const c = { rec: e.name, param: e.param, body: e.body, env };
      return ev(e.rest, { name: e.name, v: c, next: env });
    }
  }
  throw new Error("bad expression");
}

const num = (n) => ({ t: "num", n });
const v = (name) => ({ t: "var", name });
const bin = (t, a, b) => ({ t, a, b });
const iff = (c, a, b) => ({ t: "if", c, a, b });
const app = (f, ...as) => as.reduce((g, a) => ({ t: "app", f: g, a }), f);

const fib = { t: "letrec", name: "fib", param: "n",
  body: iff(bin("lt", v("n"), num(2)), v("n"), bin("add", app(v("fib"), bin("sub", v("n"), num(1))), app(v("fib"), bin("sub", v("n"), num(2))))),
  rest: app(v("fib"), num(30)) };
const takBody = iff(bin("lt", v("y"), v("x")),
  app(v("tak"),
    app(v("tak"), bin("sub", v("x"), num(1)), v("y"), v("z")),
    app(v("tak"), bin("sub", v("y"), num(1)), v("z"), v("x")),
    app(v("tak"), bin("sub", v("z"), num(1)), v("x"), v("y"))),
  v("z"));
const tak = { t: "letrec", name: "tak", param: "x",
  body: { t: "lam", param: "y", body: { t: "lam", param: "z", body: takBody } },
  rest: app(v("tak"), num(22), num(16), num(8)) };
console.log(`fib ${ev(fib, null)}\ntak ${ev(tak, null)}`);
