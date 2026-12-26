// base64_sha256: input.bin (32 MiB) encoded to Base64 (encoding/base64,
// standard, padded) and decoded back, the round trip compared, and the
// SHA-256 (crypto/sha256) of the bytes and of their Base64.
package main

import (
	"bytes"
	"crypto/sha256"
	"encoding/base64"
	"fmt"
	"os"
)

func main() {
	s, err := os.ReadFile("input.bin")
	if err != nil {
		fmt.Println("no input.bin")
		os.Exit(1)
	}
	e := make([]byte, base64.StdEncoding.EncodedLen(len(s)))
	base64.StdEncoding.Encode(e, s)
	d := make([]byte, base64.StdEncoding.DecodedLen(len(e)))
	n, err := base64.StdEncoding.Decode(d, e)
	ok := "ok"
	if err != nil || !bytes.Equal(d[:n], s) {
		ok = "differs"
	}
	fmt.Printf("encoded %d\nroundtrip %s\nsha256 %x\nsha256 of base64 %x\n", len(e), ok, sha256.Sum256(s), sha256.Sum256(e))
}
