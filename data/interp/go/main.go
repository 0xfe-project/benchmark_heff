// interp: a tree-walking interpreter of a small functional language
// (numbers, variables, +, -, <, if, one-parameter lambdas, application,
// letrec of a function), environments as linked (name, value, next) cells
// searched by name, closures capturing them; runs fib 30 and tak 22 16 8
// (curried: each partial application a closure).  The AST: a struct per
// kind behind an interface, taken apart by a type switch.
package main

import "fmt"

type expr interface{}

type (
	num    struct{ n int }
	vr     struct{ name string }
	add    struct{ a, b expr }
	sub    struct{ a, b expr }
	lt     struct{ a, b expr }
	iff    struct{ c, t, f expr }
	lam    struct {
		param string
		body  expr
	}
	app    struct{ f, a expr }
	letrec struct {
		name, param string
		body, rest  expr
	}
)

type value struct {
	n int
	c *closure
}

type closure struct {
	rec          bool
	name, param  string
	body         expr
	env          *env
}

type env struct {
	name string
	v    value
	next *env
}

func lookup(e *env, name string) value {
	for ; e != nil; e = e.next {
		if e.name == name {
			return e.v
		}
	}
	panic("unbound " + name)
}

func eval(e expr, en *env) value {
	switch e := e.(type) {
	case *num:
		return value{n: e.n}
	case *vr:
		return lookup(en, e.name)
	case *add:
		return value{n: eval(e.a, en).n + eval(e.b, en).n}
	case *sub:
		return value{n: eval(e.a, en).n - eval(e.b, en).n}
	case *lt:
		if eval(e.a, en).n < eval(e.b, en).n {
			return value{n: 1}
		}
		return value{n: 0}
	case *iff:
		if eval(e.c, en).n != 0 {
			return eval(e.t, en)
		}
		return eval(e.f, en)
	case *lam:
		return value{c: &closure{param: e.param, body: e.body, env: en}}
	case *app:
		f, a := eval(e.f, en), eval(e.a, en)
		c := f.c
		if c.rec {
			return eval(c.body, &env{c.param, a, &env{c.name, f, c.env}})
		}
		return eval(c.body, &env{c.param, a, c.env})
	case *letrec:
		c := &closure{rec: true, name: e.name, param: e.param, body: e.body, env: en}
		return eval(e.rest, &env{e.name, value{c: c}, en})
	}
	panic("bad expression")
}

func v(name string) expr      { return &vr{name} }
func n(k int) expr            { return &num{k} }
func ap(f expr, as ...expr) expr {
	for _, a := range as {
		f = &app{f, a}
	}
	return f
}

func main() {
	fib := &letrec{"fib", "n",
		&iff{&lt{v("n"), n(2)}, v("n"), &add{ap(v("fib"), &sub{v("n"), n(1)}), ap(v("fib"), &sub{v("n"), n(2)})}},
		ap(v("fib"), n(30))}
	takBody := &iff{&lt{v("y"), v("x")},
		ap(v("tak"),
			ap(v("tak"), &sub{v("x"), n(1)}, v("y"), v("z")),
			ap(v("tak"), &sub{v("y"), n(1)}, v("z"), v("x")),
			ap(v("tak"), &sub{v("z"), n(1)}, v("x"), v("y"))),
		v("z")}
	tak := &letrec{"tak", "x", &lam{"y", &lam{"z", takBody}}, ap(v("tak"), n(22), n(16), n(8))}
	fmt.Printf("fib %d\n", eval(fib, nil).n)
	fmt.Printf("tak %d\n", eval(tak, nil).n)
}
