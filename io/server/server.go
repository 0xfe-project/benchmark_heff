// The fixed opponent of the io group's http benches: one minimal HTTP/1.1
// server on 127.0.0.1, every client implementation against the same one.
//
//   GET /item/I   "item I\n", I % 16 + 1 times (text/plain)
//   GET /blob/N   N bytes, byte j = (j * 31 + 7) % 251 (N up to 64 MiB)
//
// server [-addr 127.0.0.1:18089]
package main

import (
	"flag"
	"log"
	"net/http"
	"strconv"
	"strings"
)

const maxBlob = 64 << 20

func main() {
	addr := flag.String("addr", "127.0.0.1:18089", "listen address")
	flag.Parse()
	blob := make([]byte, maxBlob)
	for j := range blob {
		blob[j] = byte((j*31 + 7) % 251)
	}
	mux := http.NewServeMux()
	mux.HandleFunc("GET /item/{i}", func(w http.ResponseWriter, r *http.Request) {
		i, err := strconv.Atoi(r.PathValue("i"))
		if err != nil || i < 0 {
			http.Error(w, "bad item", http.StatusBadRequest)
			return
		}
		body := strings.Repeat("item "+strconv.Itoa(i)+"\n", i%16+1)
		w.Header().Set("Content-Type", "text/plain")
		w.Header().Set("Content-Length", strconv.Itoa(len(body)))
		w.Write([]byte(body))
	})
	mux.HandleFunc("GET /blob/{n}", func(w http.ResponseWriter, r *http.Request) {
		n, err := strconv.Atoi(r.PathValue("n"))
		if err != nil || n < 0 || n > maxBlob {
			http.Error(w, "bad size", http.StatusBadRequest)
			return
		}
		w.Header().Set("Content-Type", "application/octet-stream")
		w.Header().Set("Content-Length", strconv.Itoa(n))
		w.Write(blob[:n])
	})
	mux.HandleFunc("GET /ping", func(w http.ResponseWriter, r *http.Request) { w.Write([]byte("pong")) })
	srv := &http.Server{Addr: *addr, Handler: mux}
	log.Fatal(srv.ListenAndServe())
}
