// bigrams: the text split into lines (strings.Split) and each line into
// words at ' '; each word and each pair of consecutive words on a line (a key
// w1 + " " + w2) counted in a map[string]int; the bigram keys sort.Strings'd.
package main

import (
	"fmt"
	"os"
	"sort"
	"strings"
)

const P = 1000000007

// the most frequent key, the smallest of those tied
func top(m map[string]int) (string, int) {
	bk, bn := "", 0
	for k, n := range m {
		if n > bn || (n == bn && k < bk) {
			bk, bn = k, n
		}
	}
	return bk, bn
}

func main() {
	data, err := os.ReadFile("input.txt")
	if err != nil {
		fmt.Println("no input.txt")
		os.Exit(1)
	}
	counts1 := map[string]int{}
	counts2 := map[string]int{}
	words, bigrams := 0, 0
	for _, line := range strings.Split(string(data), "\n") {
		if line == "" {
			continue
		}
		ws := strings.Split(line, " ")
		for i, w := range ws {
			counts1[w]++
			words++
			if i > 0 {
				counts2[ws[i-1]+" "+w]++
				bigrams++
			}
		}
	}
	keys := make([]string, 0, len(counts2))
	for k := range counts2 {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	check := 0
	for r, k := range keys {
		check = (check + (r+1)*counts2[k]) % P
	}
	tw, tn := top(counts1)
	tb, tbn := top(counts2)
	fmt.Printf("words %d\nbigrams %d\ndistinct_words %d\ndistinct_bigrams %d\n", words, bigrams, len(counts1), len(counts2))
	fmt.Printf("top_word %s %d\ntop_bigram %s %d\ncheck %d\n", tw, tn, tb, tbn, check)
}
