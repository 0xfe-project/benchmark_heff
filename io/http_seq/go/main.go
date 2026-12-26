// http_seq: N GETs of BASE/item/I, one after another, by net/http (its
// connection kept alive): the bodies' bytes added up.
package main

import (
	"fmt"
	"io"
	"net/http"
	"os"
	"strconv"
)

func main() {
	if len(os.Args) < 3 {
		fmt.Println("main BASE N")
		os.Exit(1)
	}
	base := os.Args[1]
	n, _ := strconv.Atoi(os.Args[2])
	client := &http.Client{}
	bytes := 0
	for i := 0; i < n; i++ {
		resp, err := client.Get(base + "/item/" + strconv.Itoa(i))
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
	}
	fmt.Printf("requests %d bytes %d\n", n, bytes)
}
