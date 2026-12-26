// http_bulk: M GETs of BASE/blob/SIZE, one after another, by net/http
// (kept alive), each body read whole: the bodies' bytes added up, and of
// each its first, middle and last byte.
package main

import (
	"fmt"
	"io"
	"net/http"
	"os"
	"strconv"
)

func main() {
	if len(os.Args) < 4 {
		fmt.Println("main BASE M SIZE")
		os.Exit(1)
	}
	m, _ := strconv.Atoi(os.Args[2])
	url := os.Args[1] + "/blob/" + os.Args[3]
	bytes, sample := 0, 0
	for i := 0; i < m; i++ {
		resp, err := http.Get(url)
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		b, err := io.ReadAll(resp.Body)
		resp.Body.Close()
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		bytes += len(b)
		if len(b) > 0 {
			sample += int(b[0]) + int(b[len(b)/2]) + int(b[len(b)-1])
		}
	}
	fmt.Printf("requests %d bytes %d sample %d\n", m, bytes, sample)
}
