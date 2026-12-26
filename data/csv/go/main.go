// csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
// may be quoted, "" a quote inside) read by encoding/csv, and per city:
// rows, the sum of the amounts (in cents), the sum of the quantities and
// the largest amount; the cities in byte order.
package main

import (
	"bufio"
	"encoding/csv"
	"fmt"
	"io"
	"os"
	"slices"
	"strconv"
	"strings"
)

type city struct{ rows, cents, qty, max int }

func main() {
	f, err := os.Open("input.csv")
	if err != nil {
		fmt.Println("no input.csv")
		os.Exit(1)
	}
	r := csv.NewReader(bufio.NewReaderSize(f, 1<<16))
	r.ReuseRecord = true
	if _, err := r.Read(); err != nil {
		panic(err)
	}
	cities := map[string]*city{}
	rows := 0
	for {
		rec, err := r.Read()
		if err == io.EOF {
			break
		}
		if err != nil {
			panic(err)
		}
		rows++
		cents, _ := strconv.Atoi(strings.Replace(rec[3], ".", "", 1))
		qty, _ := strconv.Atoi(rec[4])
		c := cities[rec[2]]
		if c == nil {
			c = &city{}
			cities[rec[2]] = c
		}
		c.rows++
		c.cents += cents
		c.qty += qty
		c.max = max(c.max, cents)
	}
	fmt.Printf("rows %d\n", rows)
	names := make([]string, 0, len(cities))
	for k := range cities {
		names = append(names, k)
	}
	slices.Sort(names)
	for _, k := range names {
		c := cities[k]
		fmt.Printf("%s %d %d %d %d\n", k, c.rows, c.cents, c.qty, c.max)
	}
}
