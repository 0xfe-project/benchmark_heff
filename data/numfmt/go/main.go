// numfmt: 1M integers and 1M floats formatted into one text, each on a
// line (strconv.AppendInt, strconv.AppendFloat 'f' 6): the integers
// x - 1073741823, the floats ((x % 2000001) - 1000000) / 64 with six
// decimals (each exact in binary and in six decimals, so no rounding is
// asked of any formatter), x drawn from MINSTD (x = x * 48271 %
// 2147483647, from 42), an integer and then a float each step; prints the
// text's length and byte sum.
package main

import (
	"fmt"
	"strconv"
)

const n = 1000000

func main() {
	out := make([]byte, 0, 1<<20)
	x := 42
	for i := 0; i < n; i++ {
		x = x * 48271 % 2147483647
		out = strconv.AppendInt(out, int64(x-1073741823), 10)
		out = append(out, '\n')
		x = x * 48271 % 2147483647
		out = strconv.AppendFloat(out, float64(x%2000001-1000000)/64.0, 'f', 6, 64)
		out = append(out, '\n')
	}
	sum := 0
	for _, c := range out {
		sum += int(c)
	}
	fmt.Printf("numbers %d bytes %d sum %d\n", 2*n, len(out), sum)
}
