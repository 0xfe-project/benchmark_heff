// regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
// headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
// matches counted, then the five IUB substitutions made one after another;
// prints the counts and the three lengths.  Package regexp.
package main

import (
	"fmt"
	"os"
	"regexp"
)

func main() {
	text, err := os.ReadFile("input.txt")
	if err != nil {
		fmt.Println("no input.txt")
		os.Exit(1)
	}
	seq := regexp.MustCompile(">[^\n]*\n|\n").ReplaceAll(text, nil)
	variants := []string{
		"agggtaaa|tttaccct", "[cgt]gggtaaa|tttaccc[acg]", "a[act]ggtaaa|tttacc[agt]t",
		"ag[act]gtaaa|tttac[agt]ct", "agg[act]taaa|ttta[agt]cct", "aggg[acg]aaa|ttt[cgt]ccct",
		"agggt[cgt]aa|tt[acg]accct", "agggta[cgt]a|t[acg]taccct", "agggtaa[cgt]|[acg]ttaccct",
	}
	for _, v := range variants {
		fmt.Printf("%s %d\n", v, len(regexp.MustCompile(v).FindAllIndex(seq, -1)))
	}
	subst := [][2]string{{"tHa[Nt]", "<4>"}, {"aND|caN|Ha[DS]|WaS", "<3>"}, {"a[NSt]|BY", "<2>"}, {"<[^>]*>", "|"}, {"\\|[^|][^|]*\\|", "-"}}
	s := seq
	for _, p := range subst {
		s = regexp.MustCompile(p[0]).ReplaceAllLiteral(s, []byte(p[1]))
	}
	fmt.Printf("\n%d\n%d\n%d\n", len(text), len(seq), len(s))
}
