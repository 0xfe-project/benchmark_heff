// longlived: a heap of many small long-lived objects: 1M records (id, a
// name string of its own, a score) live for the whole run, and 10 passes
// each replace every record by a new one (the same id and name, the score
// rehashed) -- 10M records made and dropped while the 1M others live
// (each a new *rec, the GC's to collect).  Prints the count, the names'
// total length and the scores' sum.
package main

import (
	"fmt"
	"strconv"
)

const (
	n      = 1000000
	passes = 10
)

type rec struct {
	id    int
	name  string
	score int
}

func main() {
	recs := make([]*rec, n)
	x := 42
	for i := range recs {
		x = x * 48271 % 2147483647
		recs[i] = &rec{i, "item" + strconv.Itoa(i), x % 1000}
	}
	for p := 0; p < passes; p++ {
		for i, old := range recs {
			recs[i] = &rec{old.id, old.name, (old.score*31 + i + p) % 1000003}
		}
	}
	names, sum := 0, 0
	for _, r := range recs {
		names += len(r.name)
		sum += r.score
	}
	fmt.Printf("records %d names %d checksum %d\n", n, names, sum)
}
