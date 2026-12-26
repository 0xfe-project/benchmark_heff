// str_concat: strconv.AppendInt into a []byte for s; fields as substrings;
// t by strings.Join of the reversed fields.
package main

import (
	"fmt"
	"strconv"
	"strings"
)

const n = 10000000

func main() {
	var b []byte
	for i := 0; i < n; i++ {
		b = strconv.AppendInt(b, int64((i*7919)%1000003), 10)
		b = append(b, ',')
	}
	s := string(b)
	var fields []string
	h, start := 0, 0
	for i := 0; i < len(s); i++ {
		if s[i] == ',' {
			f := s[start:i]
			h = (h*31 + len(f) + int(f[0])) % 1000000007
			fields = append(fields, f)
			start = i + 1
		}
	}
	for i, j := 0, len(fields)-1; i < j; i, j = i+1, j-1 {
		fields[i], fields[j] = fields[j], fields[i]
	}
	t := strings.Join(fields, ";")
	sample := 0
	for i := 0; i < len(t); i += 1000 {
		sample += int(t[i])
	}
	fmt.Printf("len_s %d\nfields %d\nhash %d\nlen_t %d\nsample %d\n", len(s), len(fields), h, len(t), sample)
}
