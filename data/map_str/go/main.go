// map_str: a mutable AVL tree, string keys "k<decimal>" (Go has no ordered map in its library).
package main

import (
	"fmt"
	"strconv"
)

const n = 1000000

type tree struct {
	k    string
	v, h int
	l, r *tree
}

func ht(t *tree) int {
	if t == nil {
		return 0
	}
	return t.h
}
func upd(t *tree)              { t.h = 1 + max(ht(t.l), ht(t.r)) }
func rotR(y *tree) *tree       { x := y.l; y.l = x.r; x.r = y; upd(y); upd(x); return x }
func rotL(x *tree) *tree       { y := x.r; x.r = y.l; y.l = x; upd(x); upd(y); return y }
func bal(t *tree) *tree {
	upd(t)
	b := ht(t.l) - ht(t.r)
	if b > 1 {
		if ht(t.l.l) < ht(t.l.r) {
			t.l = rotL(t.l)
		}
		return rotR(t)
	}
	if b < -1 {
		if ht(t.r.r) < ht(t.r.l) {
			t.r = rotR(t.r)
		}
		return rotL(t)
	}
	return t
}

var size = 0

func insert(t *tree, k string, v int) *tree {
	if t == nil {
		size++
		return &tree{k: k, v: v, h: 1}
	}
	if k < t.k {
		t.l = insert(t.l, k, v)
	} else if k > t.k {
		t.r = insert(t.r, k, v)
	} else {
		t.v = v
		return t
	}
	return bal(t)
}

func lookup(t *tree, k string) (int, bool) {
	for t != nil {
		if k < t.k {
			t = t.l
		} else if k > t.k {
			t = t.r
		} else {
			return t.v, true
		}
	}
	return 0, false
}

func main() {
	var m *tree
	x := 42
	for i := 0; i < n; i++ {
		x = x * 48271 % 2147483647
		m = insert(m, "k"+strconv.Itoa(x%(2*n)), i)
	}
	hits, sum := 0, 0
	for i := 0; i < n; i++ {
		x = x * 48271 % 2147483647
		if v, ok := lookup(m, "k"+strconv.Itoa(x%(2*n))); ok {
			hits++
			sum += v
		}
	}
	fmt.Printf("size %d\nhits %d\nsum %d\n", size, hits, sum)
}
