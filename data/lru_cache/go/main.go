// lru_cache: an LRU cache of C entries from Int keys to a use count,
// driven by N accesses whose keys come from MINSTD (x = x * 48271 %
// 2147483647, from 7): r % 4 == 0 picks (r / 4) % 1000000, else
// (r / 4) % 100000.  A hit bumps the count and makes the entry the most
// recently used; a miss evicts the least recently used one when full
// (evsum += key * count) and inserts the key with count 1.  At the end
// check = sum over the entries, most recently used first, of
// (rank + 1) * (key + count), mod P.
// The Go idiom: map[int]*list.Element over a container/list whose front
// is the most recent.
package main

import (
	"container/list"
	"fmt"
)

const (
	C = 200000
	N = 10000000
	P = 1000000007
)

type entry struct {
	key, count int
}

func main() {
	cache := make(map[int]*list.Element)
	order := list.New()
	hits, misses, evictions, evsum := 0, 0, 0, 0
	x := 7
	for i := 0; i < N; i++ {
		x = x * 48271 % 2147483647
		var key int
		if x%4 == 0 {
			key = (x / 4) % 1000000
		} else {
			key = (x / 4) % 100000
		}
		if el, ok := cache[key]; ok {
			hits++
			el.Value.(*entry).count++
			order.MoveToFront(el)
		} else {
			misses++
			if order.Len() == C {
				old := order.Back()
				e := order.Remove(old).(*entry)
				delete(cache, e.key)
				evictions++
				evsum = (evsum + e.key*e.count) % P
			}
			cache[key] = order.PushFront(&entry{key, 1})
		}
	}
	check, rank := 0, 0
	for el := order.Front(); el != nil; el = el.Next() {
		e := el.Value.(*entry)
		rank++
		check = (check + rank*(e.key+e.count)) % P
	}
	fmt.Printf("hits %d\nmisses %d\nevictions %d\nevsum %d\ncheck %d\n", hits, misses, evictions, evsum, check)
}
