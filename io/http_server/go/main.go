package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"os"
	"strconv"
	"sync/atomic"
)

const greeting = "Hello, World!"

type item struct {
	ID      int    `json:"id"`
	Message string `json:"message"`
}

func main() {
	if len(os.Args) < 2 {
		fmt.Println("main PORT")
		os.Exit(1)
	}
	var plaintexts, items, bytes atomic.Int64
	http.HandleFunc("GET /plaintext", func(w http.ResponseWriter, r *http.Request) {
		plaintexts.Add(1)
		bytes.Add(int64(len(greeting)))
		w.Header().Set("Content-Type", "text/plain")
		w.Write([]byte(greeting))
	})
	http.HandleFunc("GET /json/{id}", func(w http.ResponseWriter, r *http.Request) {
		id, err := strconv.Atoi(r.PathValue("id"))
		if err != nil {
			http.Error(w, "bad id", http.StatusBadRequest)
			return
		}
		body, err := json.Marshal(item{id, greeting})
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		items.Add(1)
		bytes.Add(int64(len(body)))
		w.Header().Set("Content-Type", "application/json")
		w.Write(body)
	})
	http.HandleFunc("GET /quit", func(w http.ResponseWriter, r *http.Request) {
		fmt.Printf("plaintext %d json %d bytes %d\n", plaintexts.Load(), items.Load(), bytes.Load())
		os.Exit(0)
	})
	log.Fatal(http.ListenAndServe("127.0.0.1:"+os.Args[1], nil))
}
