package main

import (
	"fmt"
	"io"
	"log"
	"net"
	"os"
	"strconv"
)

const (
	size  = 64
	cycle = 95
)

func main() {
	if len(os.Args) < 4 {
		fmt.Println("main HOST PORT ROUNDS")
		os.Exit(1)
	}
	rounds, err := strconv.Atoi(os.Args[3])
	if err != nil {
		log.Fatal(err)
	}
	pattern := make([]byte, cycle+size)
	for j := range pattern {
		pattern[j] = byte(32 + j%cycle)
	}
	connection, err := net.Dial("tcp", net.JoinHostPort(os.Args[1], os.Args[2]))
	if err != nil {
		log.Fatal(err)
	}
	defer connection.Close()
	reply := make([]byte, size)
	bytes, sum := 0, 0
	for i := range rounds {
		start := i % cycle
		if _, err := connection.Write(pattern[start : start+size]); err != nil {
			log.Fatal(err)
		}
		n, err := io.ReadFull(connection, reply)
		if err != nil {
			log.Fatal(err)
		}
		bytes += n
		sum += int(reply[i%size])
	}
	fmt.Printf("rounds %d bytes %d sum %d\n", rounds, bytes, sum)
}
