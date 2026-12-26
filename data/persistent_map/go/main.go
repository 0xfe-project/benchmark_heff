// persistent_map: a persistent (immutable, path-copying) AVL map from int
// to int, written here (Go has no persistent map): 300k inserts of MINSTD
// keys x % 1M (x = x * 48271 % 2147483647, from 42), the version kept, then
// 150k deletes; 300k more keys looked up in both versions.  Prints both
// sizes, both hit counts and the sum of the last version's values.
package main

import "fmt"

const n = 300000

type tree struct {
	k, v int
	h    int
	l, r *tree
}

func height(t *tree) int {
	if t == nil {
		return 0
	}
	return t.h
}

func node(l *tree, k, v int, r *tree) *tree {
	return &tree{k, v, max(height(l), height(r)) + 1, l, r}
}

func bal(l *tree, k, v int, r *tree) *tree {
	hl, hr := height(l), height(r)
	if hl > hr+1 {
		if height(l.l) >= height(l.r) {
			return node(l.l, l.k, l.v, node(l.r, k, v, r))
		}
		return node(node(l.l, l.k, l.v, l.r.l), l.r.k, l.r.v, node(l.r.r, k, v, r))
	}
	if hr > hl+1 {
		if height(r.r) >= height(r.l) {
			return node(node(l, k, v, r.l), r.k, r.v, r.r)
		}
		return node(node(l, k, v, r.l.l), r.l.k, r.l.v, node(r.l.r, r.k, r.v, r.r))
	}
	return node(l, k, v, r)
}

func insert(t *tree, k, v int) *tree {
	switch {
	case t == nil:
		return node(nil, k, v, nil)
	case k < t.k:
		return bal(insert(t.l, k, v), t.k, t.v, t.r)
	case k > t.k:
		return bal(t.l, t.k, t.v, insert(t.r, k, v))
	}
	return node(t.l, k, v, t.r)
}

func removeMin(t *tree) *tree {
	if t.l == nil {
		return t.r
	}
	return bal(removeMin(t.l), t.k, t.v, t.r)
}

func del(t *tree, k int) *tree {
	switch {
	case t == nil:
		return nil
	case k < t.k:
		return bal(del(t.l, k), t.k, t.v, t.r)
	case k > t.k:
		return bal(t.l, t.k, t.v, del(t.r, k))
	case t.l == nil:
		return t.r
	case t.r == nil:
		return t.l
	}
	m := t.r
	for m.l != nil {
		m = m.l
	}
	return bal(t.l, m.k, m.v, removeMin(t.r))
}

func member(t *tree, k int) bool {
	for t != nil {
		switch {
		case k < t.k:
			t = t.l
		case k > t.k:
			t = t.r
		default:
			return true
		}
	}
	return false
}

func fold(t *tree, size, sum *int) {
	for ; t != nil; t = t.r {
		fold(t.l, size, sum)
		*size++
		*sum += t.v
	}
}

func main() {
	x := 42
	var m *tree
	for i := 0; i < n; i++ {
		x = x * 48271 % 2147483647
		m = insert(m, x%1000000, i)
	}
	v1 := m
	for i := 0; i < n/2; i++ {
		x = x * 48271 % 2147483647
		m = del(m, x%1000000)
	}
	h1, h2 := 0, 0
	for i := 0; i < n; i++ {
		x = x * 48271 % 2147483647
		if member(v1, x%1000000) {
			h1++
		}
		if member(m, x%1000000) {
			h2++
		}
	}
	var s1, t1, s2, t2 int
	fold(v1, &s1, &t1)
	fold(m, &s2, &t2)
	fmt.Printf("size1 %d size2 %d hits1 %d hits2 %d sum %d\n", s1, s2, h1, h2, t2)
}
