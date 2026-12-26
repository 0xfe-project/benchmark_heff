// cfold: the Perceus paper's cfold benchmark.  An expression tree made by
// mk(D, 1) (mk(0, v) is Var 1 if v == 0 else Val v; else
// Add(mk(n-1, v+1), mk(n-1, max(v-1, 0)))), evaluated (Var as 0); then
// reassociated (the sums and products made right-leaning chains), constant
// folded bottom up, and evaluated again.  Prints both values.  The chains
// are 2^D long and every pass recurses down them (goroutine stacks grow).
// Immutable GC'd nodes, a struct with a tag, a new one built wherever the
// algorithm builds one.
package main

import "fmt"

const d = 21

const (
	tVar = iota
	tVal
	tAdd
	tMul
)

type expr struct {
	tag  int
	v    int
	l, r *expr
}

func leaf(tag, v int) *expr      { return &expr{tag: tag, v: v} }
func bin(tag int, l, r *expr) *expr { return &expr{tag: tag, l: l, r: r} }

func mk(n, v int) *expr {
	if n == 0 {
		if v == 0 {
			return leaf(tVar, 1)
		}
		return leaf(tVal, v)
	}
	return bin(tAdd, mk(n-1, v+1), mk(n-1, max(v-1, 0)))
}

// (append_add for tAdd, append_mul for tMul)
func appendOp(tag int, e0, e3 *expr) *expr {
	if e0.tag == tag {
		return bin(tag, e0.l, appendOp(tag, e0.r, e3))
	}
	return bin(tag, e0, e3)
}

func reassoc(e *expr) *expr {
	if e.tag == tAdd || e.tag == tMul {
		return appendOp(e.tag, reassoc(e.l), reassoc(e.r))
	}
	return e
}

func op(tag, a, b int) int {
	if tag == tAdd {
		return a + b
	}
	return a * b
}

func cfold(e *expr) *expr {
	if e.tag != tAdd && e.tag != tMul {
		return e
	}
	a, b := cfold(e.l), cfold(e.r)
	if a.tag == tVal {
		if b.tag == tVal {
			return leaf(tVal, op(e.tag, a.v, b.v))
		}
		if b.tag == e.tag && b.r.tag == tVal {
			return bin(e.tag, leaf(tVal, op(e.tag, a.v, b.r.v)), b.l)
		}
		if b.tag == e.tag && b.l.tag == tVal {
			return bin(e.tag, leaf(tVal, op(e.tag, a.v, b.l.v)), b.r)
		}
	}
	return bin(e.tag, a, b)
}

func eval(e *expr) int {
	switch e.tag {
	case tVar:
		return 0
	case tVal:
		return e.v
	case tAdd:
		return eval(e.l) + eval(e.r)
	}
	return eval(e.l) * eval(e.r)
}

func main() {
	e := mk(d, 1)
	fmt.Println(eval(e))
	fmt.Println(eval(cfold(reassoc(e))))
}
