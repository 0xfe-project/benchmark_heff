// fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
// ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
// against cumulative probabilities, lines of 60), then its
// reverse-complement (each record's sequence reversed and complemented,
// lines of 60); prints each text's length and Adler-32 (hash/adler32).
package main

import (
	"bytes"
	"fmt"
	"hash/adler32"
)

const n = 1000000

const alu = "GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA"

type prob struct {
	c byte
	p float64
}

var iub = []prob{{'a', 0.27}, {'c', 0.12}, {'g', 0.12}, {'t', 0.27}, {'B', 0.02}, {'D', 0.02}, {'H', 0.02}, {'K', 0.02},
	{'M', 0.02}, {'N', 0.02}, {'R', 0.02}, {'S', 0.02}, {'V', 0.02}, {'W', 0.02}, {'Y', 0.02}}
var homo = []prob{{'a', 0.3029549426680}, {'c', 0.1979883004921}, {'g', 0.1975473066391}, {'t', 0.3015094502008}}

var last = 42

func random() float64 {
	last = (last*3877 + 29573) % 139968
	return float64(last) / 139968.0
}

func repeat(o *bytes.Buffer, header, src string, count int) {
	o.WriteString(header)
	for i := 0; i < count; {
		for k := 0; k < 60 && i < count; k, i = k+1, i+1 {
			o.WriteByte(src[i%len(src)])
		}
		o.WriteByte('\n')
	}
}

func randomly(o *bytes.Buffer, header string, t []prob, count int) {
	o.WriteString(header)
	cum := make([]float64, len(t))
	p := 0.0
	for i, x := range t {
		p += x.p
		cum[i] = p
	}
	for i := 0; i < count; {
		for k := 0; k < 60 && i < count; k, i = k+1, i+1 {
			r := random()
			j := 0
			for j < len(t)-1 && !(r < cum[j]) {
				j++
			}
			o.WriteByte(t[j].c)
		}
		o.WriteByte('\n')
	}
}

func revcomp(s []byte) []byte {
	var comp [256]byte
	for c := range comp {
		comp[c] = byte(c)
	}
	from, to := "ACBDGHKMNSRUTWVYacbdghkmnsrutwvy", "TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR"
	for i := range from {
		comp[from[i]] = to[i]
	}
	var o bytes.Buffer
	o.Grow(len(s))
	var seq []byte
	for len(s) > 0 {
		e := bytes.IndexByte(s, '\n') + 1
		o.Write(s[:e])
		s = s[e:]
		seq = seq[:0]
		for len(s) > 0 && s[0] != '>' {
			e := bytes.IndexByte(s, '\n')
			seq = append(seq, s[:e]...)
			s = s[e+1:]
		}
		for k := len(seq); k > 0; {
			for m := 0; m < 60 && k > 0; m++ {
				k--
				o.WriteByte(comp[seq[k]])
			}
			o.WriteByte('\n')
		}
	}
	return o.Bytes()
}

func main() {
	var f bytes.Buffer
	repeat(&f, ">ONE Homo sapiens alu\n", alu, 2*n)
	randomly(&f, ">TWO IUB ambiguity codes\n", iub, 3*n)
	randomly(&f, ">THREE Homo sapiens frequency\n", homo, 5*n)
	r := revcomp(f.Bytes())
	fmt.Printf("fasta %d %d\nrevcomp %d %d\n", f.Len(), adler32.Checksum(f.Bytes()), len(r), adler32.Checksum(r))
}
