// graphemes: input.txt split into lines and words (' '), each word into
// grapheme clusters by ranging over its runes with the restricted rule (the
// standard library has no UAX #29 segmentation); clusters counted in a
// map[string]int keyed by substrings of the word; each word reversed by
// clusters into a strings.Builder, the reversed text hashed rune by rune:
// h = (h * 31 + r) mod 1000000007.
package main

import (
	"fmt"
	"os"
	"strings"
	"unicode/utf8"
)

const P = 1000000007

func extends(r rune) bool {
	return (r >= 0x300 && r <= 0x36F) || r == 0xFE0F || r == 0x20E3 || (r >= 0x1F3FB && r <= 0x1F3FF) || r == 0x200D
}

func regional(r rune) bool { return r >= 0x1F1E6 && r <= 0x1F1FF }

// (the word's grapheme clusters, appended to g)
func clusters(word string, g []string) []string {
	start := 0
	var prev rune
	lone := false // the cluster so far is one regional indicator
	for i, r := range word {
		if i > 0 && (extends(r) || prev == 0x200D || (regional(r) && lone)) {
			lone = false
		} else {
			if i > 0 {
				g = append(g, word[start:i])
			}
			start = i
			lone = regional(r)
		}
		prev = r
	}
	if len(word) > 0 {
		g = append(g, word[start:])
	}
	return g
}

func main() {
	data, err := os.ReadFile("input.txt")
	if err != nil {
		fmt.Println("no input.txt")
		os.Exit(1)
	}
	text := strings.TrimSuffix(string(data), "\n")
	counts := map[string]int{}
	var reversed strings.Builder
	reversed.Grow(len(data))
	lines, words, graphemes, scalars := 0, 0, 0, 0
	var g []string
	for _, line := range strings.Split(text, "\n") {
		lines++
		for j, word := range strings.Split(line, " ") {
			words++
			g = clusters(word, g[:0])
			graphemes += len(g)
			for _, c := range g {
				counts[c]++
			}
			scalars += utf8.RuneCountInString(word)
			if j > 0 {
				reversed.WriteByte(' ')
			}
			for k := len(g) - 1; k >= 0; k-- {
				reversed.WriteString(g[k])
			}
		}
		reversed.WriteByte('\n')
	}
	h := 0
	for _, r := range reversed.String() {
		h = (h*31 + int(r)) % P
	}
	best := 0
	for _, c := range counts {
		best = max(best, c)
	}
	fmt.Printf("lines %d\nwords %d\ngraphemes %d\nscalars %d\ndistinct %d\nmaxcount %d\nhash %d\n",
		lines, words, graphemes, scalars, len(counts), best, h)
}
