package main

import (
	"flag"
	"log"
	"net"
	"net/http"
	"strconv"
	"strings"
)

const maxBlob = 64 << 20

func serveEcho(listener net.Listener) {
	for {
		connection, err := listener.Accept()
		if err != nil {
			log.Fatal(err)
		}
		go func() {
			defer connection.Close()
			buffer := make([]byte, 64<<10)
			for {
				n, err := connection.Read(buffer)
				if err != nil {
					return
				}
				if _, err := connection.Write(buffer[:n]); err != nil {
					return
				}
			}
		}()
	}
}

func main() {
	addr := flag.String("addr", "127.0.0.1:18089", "listen address")
	echo := flag.String("echo", "127.0.0.1:18090", "TCP echo listen address")
	flag.Parse()
	listener, err := net.Listen("tcp", *echo)
	if err != nil {
		log.Fatal(err)
	}
	go serveEcho(listener)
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
