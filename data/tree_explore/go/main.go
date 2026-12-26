// tree_explore: every root-to-leaf path of a tree of depth N (its subtrees
// shared, make(n) = Node(t, n, t) with t = make(n-1)) walked depth first,
// left (true) first, the direct version of the choose/get/put program: at
// each node the state s becomes operator(s, v), not restored when the walk
// backtracks; a leaf gives the state, and each node maps what its subtree
// gave by operator(v, x).  The results are collected into one slice (each
// node mapping its subtree's range in place); its maximum is the state the
// next of 10 rounds starts from.
package main

import "fmt"

const n = 21

type node struct { // nil is a Leaf
	l *node
	v int
	r *node
}

func operator(x, y int) int {
	d := x - 503*y + 37
	if d < 0 {
		d = -d
	}
	return d % 1009
}

func make_(k int) *node {
	if k == 0 {
		return nil
	}
	t := make_(k - 1)
	return &node{t, k, t}
}

var state int

func explore(t *node, out []int) []int {
	if t == nil {
		return append(out, state)
	}
	for _, b := range [2]bool{true, false} {
		start := len(out)
		state = operator(state, t.v)
		child := t.r
		if b {
			child = t.l
		}
		out = explore(child, out)
		for i := start; i < len(out); i++ {
			out[i] = operator(t.v, out[i])
		}
	}
	return out
}

func main() {
	tree := make_(n)
	state = 0
	for round := 0; round < 10; round++ {
		out := explore(tree, nil)
		m := out[0]
		for _, x := range out[1:] {
			if x > m {
				m = x
			}
		}
		state = m
	}
	fmt.Println(state)
}
