// pipe: stdin to stdout, a line at a time (bufio): each line as
// "N\tLINE\n", N its number from 1, LINE with a-z made A-Z.
package main

import (
	"bufio"
	"io"
	"os"
	"strconv"
)

func main() {
	r := bufio.NewReaderSize(os.Stdin, 1<<16)
	w := bufio.NewWriterSize(os.Stdout, 1<<16)
	defer w.Flush()
	var num []byte
	no := 0
	for {
		line, err := r.ReadSlice('\n')
		if err == bufio.ErrBufferFull {
			panic("line too long")
		}
		if len(line) > 0 && line[len(line)-1] == '\n' {
			line = line[:len(line)-1]
		} else if len(line) == 0 && err == io.EOF {
			break
		}
		no++
		num = strconv.AppendInt(num[:0], int64(no), 10)
		w.Write(num)
		w.WriteByte('\t')
		for i, c := range line {
			if c >= 'a' && c <= 'z' {
				line[i] = c - 32
			}
		}
		w.Write(line)
		w.WriteByte('\n')
		if err == io.EOF {
			break
		}
	}
}
