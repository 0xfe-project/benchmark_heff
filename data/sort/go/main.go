// sort: the library's sort (slices.Sort, slices.SortFunc) of 1M ints, 300k
// strings ("s" and a number, by bytes) and 500k records (by key, then id
// descending), all drawn from one MINSTD stream (x = x * 48271 %
// 2147483647, from 42).  Each sorted sequence's checksum: the sum of
// (rank + 1) * value mod 1e9+7 (a string's value its number, a record's
// its id).
package main

import (
	"cmp"
	"fmt"
	"slices"
	"strconv"
)

const (
	ni = 1000000
	ns = 300000
	nr = 500000
	m  = 1000000007
)

type rec struct{ key, id int }

func main() {
	x := 42
	next := func() int { x = x * 48271 % 2147483647; return x }
	ints := make([]int, ni)
	for i := range ints {
		ints[i] = next()
	}
	strs := make([]string, ns)
	for i := range strs {
		strs[i] = "s" + strconv.Itoa(next())
	}
	recs := make([]rec, nr)
	for i := range recs {
		recs[i] = rec{next() % 1000, i}
	}
	slices.Sort(ints)
	slices.Sort(strs)
	slices.SortFunc(recs, func(a, b rec) int {
		if c := cmp.Compare(a.key, b.key); c != 0 {
			return c
		}
		return cmp.Compare(b.id, a.id)
	})
	ci, cs, cr := 0, 0, 0
	for i, v := range ints {
		ci = (ci + (i+1)*v) % m
	}
	for i, s := range strs {
		v, _ := strconv.Atoi(s[1:])
		cs = (cs + (i+1)*v) % m
	}
	for i, r := range recs {
		cr = (cr + (i+1)*r.id) % m
	}
	fmt.Printf("ints %d\nstrings %d\nrecords %d\n", ci, cs, cr)
}
