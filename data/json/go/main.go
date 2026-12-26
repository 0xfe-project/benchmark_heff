// json: input.json parsed by encoding/json into a tree of any (maps,
// slices, float64s, strings, bools, nil), the tree walked (how many
// objects, arrays, numbers and their sum, strings and their bytes,
// booleans and nulls), then written back minified by json.Marshal (its
// keys sorted: the same length), whose length is printed.
package main

import (
	"encoding/json"
	"fmt"
	"os"
)

type tally struct{ objects, arrays, numbers, sum, strings, bytes, bools, nulls int }

func (t *tally) walk(v any) {
	switch v := v.(type) {
	case nil:
		t.nulls++
	case bool:
		t.bools++
	case float64:
		t.numbers++
		t.sum += int(v)
	case string:
		t.strings++
		t.bytes += len(v)
	case []any:
		t.arrays++
		for _, x := range v {
			t.walk(x)
		}
	case map[string]any:
		t.objects++
		for _, x := range v {
			t.walk(x)
		}
	}
}

func main() {
	text, err := os.ReadFile("input.json")
	if err != nil {
		fmt.Println("no input.json")
		os.Exit(1)
	}
	var root any
	if err := json.Unmarshal(text, &root); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	var t tally
	t.walk(root)
	out, err := json.Marshal(root)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	fmt.Printf("objects %d arrays %d numbers %d sum %d strings %d bytes %d bools %d nulls %d\nlength %d\n",
		t.objects, t.arrays, t.numbers, t.sum, t.strings, t.bytes, t.bools, t.nulls, len(out))
}
