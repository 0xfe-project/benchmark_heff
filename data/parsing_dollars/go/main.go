// parsing_dollars: a parser of lines of '$'s reading characters made on
// demand by a feeder struct (its i, j: for i in 1..N, a '\n' then i
// '$'s, then one more '\n'); each line's count emitted to a summer
// struct; read reports stop by its ok, which leaves the parse loop.
package main

import "fmt"

const N = 30000

type Feeder struct{ n, i, j int }

//go:noinline
func (f *Feeder) read() (byte, bool) {
	if f.i > f.n {
		return 0, false // stop
	}
	if f.j == 0 {
		f.i++
		f.j = f.i
		return '\n', true
	}
	f.j--
	return '$', true
}

type Summer struct{ sum int }

//go:noinline
func (s *Summer) emit(a int) { s.sum += a }

func parse(f *Feeder, s *Summer) {
	a := 0
	for {
		c, ok := f.read()
		if !ok {
			return
		}
		switch c {
		case '$':
			a++
		case '\n':
			s.emit(a)
			a = 0
		default:
			return
		}
	}
}

func main() {
	f := &Feeder{n: N}
	s := &Summer{}
	parse(f, s)
	fmt.Println(s.sum)
}
