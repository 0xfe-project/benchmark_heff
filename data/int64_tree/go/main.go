// int64_tree: an unbalanced binary search tree of int64 keys, GC'd
// pointer nodes, inserted into in place.
package main

import "fmt"

const count = 1000000

type node struct {
	l, r *node
	k    int64
}

func next(x int64) int64 { return int64(uint64(x)*6364136223846793005 + 1442695040888963407) }

func insert(t **node, k int64) {
	for *t != nil {
		if k < (*t).k {
			t = &(*t).l
		} else if (*t).k < k {
			t = &(*t).r
		} else {
			return
		}
	}
	*t = &node{k: k}
}

func member(t *node, k int64) bool {
	for t != nil {
		if k < t.k {
			t = t.l
		} else if t.k < k {
			t = t.r
		} else {
			return true
		}
	}
	return false
}

func sum(acc int64, t *node) int64 {
	for t != nil {
		acc = sum(acc, t.l) + t.k
		t = t.r
	}
	return acc
}

func found(t *node, x int64) int {
	n := 0
	for i := 0; i < count; i++ {
		x = next(x)
		if member(t, x) {
			n++
		}
	}
	return n
}

func main() {
	var t *node
	x := int64(1)
	for i := 0; i < count; i++ {
		x = next(x)
		insert(&t, x)
	}
	hits := found(t, 1) + found(t, 2)
	fmt.Printf("check %d %d\n", hits, sum(0, t))
}
