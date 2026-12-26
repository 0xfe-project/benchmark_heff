// str_words: words split at ' ' and '\n', counted in a map, keys sorted.
package main

import (
	"fmt"
	"os"
	"sort"
)

func main() {
	s, err := os.ReadFile("input.txt")
	if err != nil {
		fmt.Println("no input.txt")
		os.Exit(1)
	}
	counts := map[string]int{}
	words, start := 0, 0
	for i := 0; i <= len(s); i++ {
		if i == len(s) || s[i] == ' ' || s[i] == '\n' {
			if start < i {
				counts[string(s[start:i])]++
				words++
			}
			start = i + 1
		}
	}
	keys := make([]string, 0, len(counts))
	for k := range counts {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	best, sum := 0, 0
	for j, k := range keys {
		c := counts[k]
		best = max(best, c)
		sum = (sum + (j+1)*c) % 1000000007
	}
	fmt.Printf("words %d\ndistinct %d\nmax %d\ncheck %d\n", words, len(keys), best, sum)
}
