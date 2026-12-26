// bigfile: read IN whole, sum its bytes and count newlines, write it to
// OUT, read OUT back and compare, remove OUT.
package main

import (
	"bytes"
	"fmt"
	"os"
)

func main() {
	if len(os.Args) < 3 {
		fmt.Println("main IN OUT")
		os.Exit(1)
	}
	in, out := os.Args[1], os.Args[2]
	s, err := os.ReadFile(in)
	if err != nil {
		fmt.Println("cannot read", in)
		os.Exit(1)
	}
	var sum, nl int64
	for _, b := range s {
		sum += int64(b)
		if b == '\n' {
			nl++
		}
	}
	werr := os.WriteFile(out, s, 0o644)
	back, rerr := os.ReadFile(out)
	os.Remove(out)
	if werr != nil {
		fmt.Println("cannot write", out)
		os.Exit(1)
	}
	copyRes := "ok"
	if rerr != nil {
		copyRes = "unread"
	} else if !bytes.Equal(back, s) {
		copyRes = "differs"
	}
	fmt.Printf("bytes %d lines %d sum %d copy %s\n", len(s), nl, sum, copyRes)
}
