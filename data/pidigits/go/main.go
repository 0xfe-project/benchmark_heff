// pidigits: the benchmarks game's pidigits, N = 5000 digits of pi by the
// unbounded spigot (Gibbons) on math/big Ints; ten digits a line, then a
// tab, ':' and how many so far.
package main

import (
	"bufio"
	"fmt"
	"math/big"
	"os"
)

const n = 5000

func main() {
	w := bufio.NewWriter(os.Stdout)
	defer w.Flush()
	acc, den, num := big.NewInt(0), big.NewInt(1), big.NewInt(1)
	t, d, r := new(big.Int), new(big.Int), new(big.Int)
	line := make([]byte, 0, 10)
	for k, i := int64(0), 0; i < n; {
		k++
		k2 := big.NewInt(k*2 + 1)
		acc.Add(acc, t.Lsh(num, 1))
		acc.Mul(acc, k2)
		den.Mul(den, k2)
		num.Mul(num, big.NewInt(k))
		if num.Cmp(acc) > 0 {
			continue
		}
		t.Mul(num, big.NewInt(3))
		t.Add(t, acc)
		d.QuoRem(t, den, r)
		if r.Add(r, num).Cmp(den) >= 0 {
			continue
		}
		line = append(line, byte('0'+d.Int64()))
		i++
		if i%10 == 0 || i == n {
			fmt.Fprintf(w, "%-10s\t:%d\n", line, i)
			line = line[:0]
		}
		acc.Sub(acc, t.Mul(den, d))
		acc.Mul(acc, big.NewInt(10))
		num.Mul(num, big.NewInt(10))
	}
}
