// simplify: random expression trees (constants, x, +, -, *, negation;
// drawn from MINSTD, x = x * 48271 % 2147483647 from 42), each one's
// derivative by x (raw, sharing its subtrees), then that simplified bottom
// up by rewriting (constant folding mod 1000003, x+0, x*1, x*0, --x); the
// sizes of the three and the simplified one's value at x = 3 summed over
// the trees.  Nodes are *expr structs with a kind tag, GC'd.
package main

import "fmt"

const (
	m     = 1000003
	trees = 3000
	depth = 14
)

type kind int

const (
	kConst kind = iota
	kVar
	kAdd
	kSub
	kMul
	kNeg
)

type expr struct {
	k    kind
	c    int
	a, b *expr
}

var seed = 42

func next() int { seed = seed * 48271 % 2147483647; return seed }

func cnst(c int) *expr { return &expr{k: kConst, c: c} }

func gen(d int) *expr {
	x := next()
	if d == 0 || x%6 == 0 {
		y := next()
		if y%3 == 0 {
			return &expr{k: kVar}
		}
		return cnst(y % 10)
	}
	op := x % 4
	if op == 0 {
		return &expr{k: kNeg, a: gen(d - 1)}
	}
	a := gen(d - 1)
	b := gen(d - 1)
	return &expr{k: [...]kind{kAdd, kSub, kMul}[op-1], a: a, b: b}
}

func deriv(e *expr) *expr {
	switch e.k {
	case kConst:
		return cnst(0)
	case kVar:
		return cnst(1)
	case kAdd, kSub:
		return &expr{k: e.k, a: deriv(e.a), b: deriv(e.b)}
	case kMul:
		return &expr{k: kAdd, a: &expr{k: kMul, a: deriv(e.a), b: e.b}, b: &expr{k: kMul, a: e.a, b: deriv(e.b)}}
	}
	return &expr{k: kNeg, a: deriv(e.a)}
}

func is(e *expr, c int) bool { return e.k == kConst && e.c == c }

func add(a, b *expr) *expr {
	switch {
	case a.k == kConst && b.k == kConst:
		return cnst((a.c + b.c) % m)
	case is(a, 0):
		return b
	case is(b, 0):
		return a
	}
	return &expr{k: kAdd, a: a, b: b}
}

func sub(a, b *expr) *expr {
	switch {
	case a.k == kConst && b.k == kConst:
		return cnst(((a.c-b.c)%m + m) % m)
	case is(b, 0):
		return a
	}
	return &expr{k: kSub, a: a, b: b}
}

func mul(a, b *expr) *expr {
	switch {
	case a.k == kConst && b.k == kConst:
		return cnst(a.c * b.c % m)
	case is(a, 0), is(b, 0):
		return cnst(0)
	case is(a, 1):
		return b
	case is(b, 1):
		return a
	}
	return &expr{k: kMul, a: a, b: b}
}

func neg(a *expr) *expr {
	switch a.k {
	case kConst:
		return cnst((m - a.c) % m)
	case kNeg:
		return a.a
	}
	return &expr{k: kNeg, a: a}
}

func simplify(e *expr) *expr {
	switch e.k {
	case kAdd:
		return add(simplify(e.a), simplify(e.b))
	case kSub:
		return sub(simplify(e.a), simplify(e.b))
	case kMul:
		return mul(simplify(e.a), simplify(e.b))
	case kNeg:
		return neg(simplify(e.a))
	}
	return e
}

func size(e *expr) int {
	n := 1
	if e.a != nil {
		n += size(e.a)
	}
	if e.b != nil {
		n += size(e.b)
	}
	return n
}

func value(e *expr) int {
	switch e.k {
	case kConst:
		return e.c
	case kVar:
		return 3
	case kAdd:
		return (value(e.a) + value(e.b)) % m
	case kSub:
		return ((value(e.a)-value(e.b))%m + m) % m
	case kMul:
		return value(e.a) * value(e.b) % m
	}
	return (m - value(e.a)) % m
}

func main() {
	se, sd, ss, ev := 0, 0, 0, 0
	for t := 0; t < trees; t++ {
		e := gen(depth)
		d := deriv(e)
		s := simplify(d)
		se += size(e)
		sd += size(d)
		ss += size(s)
		ev = (ev + value(s)) % m
	}
	fmt.Printf("trees %d sizes %d %d %d eval %d\n", trees, se, sd, ss, ev)
}
