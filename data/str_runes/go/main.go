// str_runes: `for _, r := range s` over the input, PASSES times.
package main

import (
	"fmt"
	"os"
)

const passes = 8

func main() {
	b, err := os.ReadFile("input.txt")
	if err != nil {
		fmt.Println("no input.txt")
		os.Exit(1)
	}
	s := string(b)
	n, k, sum := 0, 0, 0
	for p := 0; p < passes; p++ {
		for _, r := range s {
			n++
			if r >= 128 {
				k++
				sum += int(r)
			}
		}
	}
	fmt.Printf("runes %d\nnonascii %d\ncpsum %d\n", n, k, sum)
}
