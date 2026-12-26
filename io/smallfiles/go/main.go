// smallfiles: N small files made in DIR (file i: "file i\n", i % 50 + 1
// times), the directory listed (sorted), each read back, each removed,
// and DIR removed.  `main DIR N`.
package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"
)

func main() {
	if len(os.Args) < 3 {
		fmt.Println("main DIR N")
		os.Exit(1)
	}
	dir := os.Args[1]
	n, _ := strconv.Atoi(os.Args[2])
	os.MkdirAll(dir, 0o777)
	written := 0
	for i := 0; i < n; i++ {
		content := strings.Repeat(fmt.Sprintf("file %d\n", i), i%50+1)
		if os.WriteFile(filepath.Join(dir, fmt.Sprintf("f%d.txt", i)), []byte(content), 0o644) == nil {
			written++
		}
	}
	entries, _ := os.ReadDir(dir) // sorted by name
	bytes := 0
	for _, e := range entries {
		b, err := os.ReadFile(filepath.Join(dir, e.Name()))
		if err == nil {
			bytes += len(b)
		}
	}
	removed := 0
	for _, e := range entries {
		if os.Remove(filepath.Join(dir, e.Name())) == nil {
			removed++
		}
	}
	os.Remove(dir)
	fmt.Printf("files %d listed %d bytes %d removed %d\n", written, len(entries), bytes, removed)
}
