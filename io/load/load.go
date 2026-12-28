package main

import (
	"bufio"
	"encoding/json"
	"flag"
	"fmt"
	"io"
	"log"
	"net"
	"net/http"
	"time"
)

const greeting = "Hello, World!"

type client struct {
	connection net.Conn
	reader     *bufio.Reader
	addr       string
}

func (c *client) get(path string) (string, error) {
	_, err := fmt.Fprintf(c.connection, "GET %s HTTP/1.1\r\nHost: %s\r\nUser-Agent: load\r\nAccept: text/plain,application/json;q=0.9,*/*;q=0.8\r\nConnection: keep-alive\r\n\r\n", path, c.addr)
	if err != nil {
		return "", err
	}
	response, err := http.ReadResponse(c.reader, nil)
	if err != nil {
		return "", err
	}
	defer response.Body.Close()
	body, err := io.ReadAll(response.Body)
	if err != nil {
		return "", err
	}
	if response.StatusCode != http.StatusOK {
		return "", fmt.Errorf("%s: status %d", path, response.StatusCode)
	}
	return string(body), nil
}

func (c *client) round(i int) error {
	plain, err := c.get("/plaintext")
	if err != nil {
		return err
	}
	if plain != greeting {
		return fmt.Errorf("plaintext: %q", plain)
	}
	text, err := c.get(fmt.Sprintf("/json/%d", i))
	if err != nil {
		return err
	}
	var item struct {
		ID      int    `json:"id"`
		Message string `json:"message"`
	}
	if err := json.Unmarshal([]byte(text), &item); err != nil {
		return err
	}
	if item.ID != i || item.Message != greeting {
		return fmt.Errorf("json %d: %q", i, text)
	}
	return nil
}

func session(connection net.Conn, addr string, rounds int) error {
	defer connection.Close()
	c := &client{connection, bufio.NewReader(connection), addr}
	var failure error
	for i := 0; i < rounds && failure == nil; i++ {
		failure = c.round(i)
	}
	connection.SetDeadline(time.Now().Add(2 * time.Second))
	c.get("/quit")
	return failure
}

func main() {
	addr := flag.String("addr", "127.0.0.1:18091", "address of the server under test")
	rounds := flag.Int("rounds", 30000, "plaintext and JSON request pairs per server")
	flag.Parse()
	for {
		connection, err := net.Dial("tcp", *addr)
		if err == nil {
			if err := session(connection, *addr, *rounds); err != nil {
				log.Print(err)
			}
		}
		time.Sleep(2 * time.Millisecond)
	}
}
