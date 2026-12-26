// lines: wc and grep at once, a line at a time (bufio.Reader): each
// line's words (runs of bytes other than space and tab), and whether
// "heff" is in it.
package main

import (
	"bufio"
	"bytes"
	"fmt"
	"io"
	"os"
)

func main() {
	if len(os.Args) < 2 {
		fmt.Println("main FILE")
		os.Exit(1)
	}
	f, err := os.Open(os.Args[1])
	if err != nil {
		fmt.Println("cannot read", os.Args[1])
		os.Exit(1)
	}
	defer f.Close()
	r := bufio.NewReaderSize(f, 1<<16)
	needle := []byte("heff")
	var lines, words, nbytes, matches int64
	for {
		line, err := r.ReadSlice('\n')
		if err == bufio.ErrBufferFull {
			// a line longer than the buffer: none in this input
			panic("line too long")
		}
		nbytes += int64(len(line))
		if len(line) > 0 && line[len(line)-1] == '\n' {
			lines++
			line = line[:len(line)-1]
		}
		inw := false
		for _, c := range line {
			if c == ' ' || c == '\t' {
				inw = false
			} else {
				if !inw {
					words++
				}
				inw = true
			}
		}
		if bytes.Contains(line, needle) {
			matches++
		}
		if err == io.EOF {
			break
		}
	}
	fmt.Printf("lines %d words %d bytes %d match %d\n", lines, words, nbytes, matches)
}
