// knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
// the >THREE sequence (upper-cased) and its k-mers counted in a
// map[string]int for k = 1, 2, 3, 4, 6, 12, 18; prints the 1-mers and
// 2-mers by count (then by name) and the counts of five sequences.
// (Counts, not the game's percentages: no float to round.)
package main

import (
	"bytes"
	"cmp"
	"fmt"
	"os"
	"slices"
)

func count(seq []byte, k int) map[string]int {
	m := map[string]int{}
	for i := 0; i+k <= len(seq); i++ {
		m[string(seq[i:i+k])]++
	}
	return m
}

func main() {
	text, err := os.ReadFile("input.txt")
	if err != nil {
		fmt.Println("no input.txt")
		os.Exit(1)
	}
	start := bytes.Index(text, []byte(">THREE"))
	start += bytes.IndexByte(text[start:], '\n') + 1
	body := text[start:]
	if end := bytes.IndexByte(body, '>'); end >= 0 {
		body = body[:end]
	}
	seq := bytes.ToUpper(bytes.ReplaceAll(body, []byte("\n"), nil))
	for k := 1; k <= 2; k++ {
		type kv struct {
			name  string
			count int
		}
		var all []kv
		for name, c := range count(seq, k) {
			all = append(all, kv{name, c})
		}
		slices.SortFunc(all, func(a, b kv) int {
			if c := cmp.Compare(b.count, a.count); c != 0 {
				return c
			}
			return cmp.Compare(a.name, b.name)
		})
		for _, e := range all {
			fmt.Printf("%s %d\n", e.name, e.count)
		}
		fmt.Println()
	}
	for _, s := range []string{"GGT", "GGTA", "GGTATT", "GGTATTTTAATT", "GGTATTTTAATTTATAGT"} {
		fmt.Printf("%d\t%s\n", count(seq, len(s))[s], s)
	}
}
