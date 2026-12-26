// rbtree_ck: the Perceus paper's rbtree-ck benchmark.  rbtree's red-black
// tree (Okasaki's insertion, as Koka's rbtree.kk writes it) from int keys
// to bools, the keys N-1, N-2, .., 0 inserted in that order (the value of
// key k is k % 10 == 0), but every FREQ-th tree made (the 0th, the
// FREQ-th, ..) kept in a list, newest first, so the old versions share
// nodes with the new ones and cannot be updated in place.  Prints the
// list's length, then the count of true values in its head (the newest
// kept) and in its last (the oldest).
// Immutable GC'd nodes, a new one built wherever the algorithm builds
// one (nil is the leaf); the kept list a linked list of trees.

package main

import "fmt"

const (
	n    = 1000000
	freq = 10
)

const (
	red   = 0
	black = 1
)

type tree struct {
	l, r *tree
	k    int
	c    int8
	v    bool
}

func node(c int8, l *tree, k int, v bool, r *tree) *tree {
	return &tree{l: l, r: r, k: k, c: c, v: v}
}

func isRed(t *tree) bool { return t != nil && t.c == red }

func balanceLeft(l *tree, k int, v bool, r *tree) *tree {
	if l == nil {
		return nil
	}
	if x := l.l; x != nil && x.c == red {
		return node(red, node(black, x.l, x.k, x.v, x.r), l.k, l.v, node(black, l.r, k, v, r))
	}
	if x := l.r; x != nil && x.c == red {
		return node(red, node(black, l.l, l.k, l.v, x.l), x.k, x.v, node(black, x.r, k, v, r))
	}
	return node(black, node(red, l.l, l.k, l.v, l.r), k, v, r)
}

func balanceRight(l *tree, k int, v bool, r *tree) *tree {
	if r == nil {
		return nil
	}
	if x := r.l; x != nil && x.c == red {
		return node(red, node(black, l, k, v, x.l), x.k, x.v, node(black, x.r, r.k, r.v, r.r))
	}
	if y := r.r; y != nil && y.c == red {
		return node(red, node(black, l, k, v, r.l), r.k, r.v, node(black, y.l, y.k, y.v, y.r))
	}
	return node(black, l, k, v, node(red, r.l, r.k, r.v, r.r))
}

func ins(t *tree, k int, v bool) *tree {
	if t == nil {
		return node(red, nil, k, v, nil)
	}
	if t.c == red {
		if k < t.k {
			return node(red, ins(t.l, k, v), t.k, t.v, t.r)
		} else if k == t.k {
			return node(red, t.l, k, v, t.r)
		}
		return node(red, t.l, t.k, t.v, ins(t.r, k, v))
	}
	if k < t.k {
		if isRed(t.l) {
			return balanceLeft(ins(t.l, k, v), t.k, t.v, t.r)
		}
		return node(black, ins(t.l, k, v), t.k, t.v, t.r)
	} else if k == t.k {
		return node(black, t.l, k, v, t.r)
	} else if isRed(t.r) {
		return balanceRight(t.l, t.k, t.v, ins(t.r, k, v))
	}
	return node(black, t.l, t.k, t.v, ins(t.r, k, v))
}

func setBlack(t *tree) *tree {
	if t == nil {
		return t
	}
	return node(black, t.l, t.k, t.v, t.r)
}

func insert(t *tree, k int, v bool) *tree {
	if isRed(t) {
		return setBlack(ins(t, k, v))
	}
	return ins(t, k, v)
}

func fold[B any](t *tree, acc B, f func(int, bool, B) B) B {
	for t != nil {
		acc = f(t.k, t.v, fold(t.l, acc, f))
		t = t.r
	}
	return acc
}

func count(t *tree) int {
	return fold(t, 0, func(k int, v bool, r int) int {
		if v {
			return r + 1
		}
		return r
	})
}

type list struct {
	t    *tree
	next *list
}

func main() {
	var t *tree
	var kept *list
	for i := 0; i < n; i++ {
		k := n - 1 - i
		t = insert(t, k, k%10 == 0)
		if i%freq == 0 {
			kept = &list{t, kept}
		}
	}
	length, last := 0, kept
	for c := kept; c != nil; c = c.next {
		length++
		last = c
	}
	fmt.Println(length)
	fmt.Println(count(kept.t))
	fmt.Println(count(last.t))
}
