// lru_cache: an LRU cache of C entries from Int keys to a use count,
// driven by N accesses whose keys come from MINSTD (x = x * 48271 %
// 2147483647, from 7): r % 4 == 0 picks (r / 4) % 1000000, else
// (r / 4) % 100000.  A hit bumps the count and makes the entry the most
// recently used; a miss evicts the least recently used one when full
// (evsum += key * count) and inserts the key with count 1.  At the end
// check = sum over the entries, most recently used first, of
// (rank + 1) * (key + count), mod P.
// The Rust idiom (no pointer-linked list): a HashMap<u64, usize> from key
// to an index into a Vec slab of nodes linked by prev/next indices; an
// evicted node's slot is reused.
use std::collections::HashMap;

const C: usize = 200000;
const N: usize = 10000000;
const P: u64 = 1000000007;
const NIL: usize = usize::MAX;

struct Node {
    key: u64,
    count: u64,
    prev: usize,
    next: usize,
}

struct Lru {
    map: HashMap<u64, usize>,
    nodes: Vec<Node>,
    head: usize, // most recently used
    tail: usize, // least recently used
}

impl Lru {
    fn new(capacity: usize) -> Self {
        Lru { map: HashMap::with_capacity(capacity), nodes: Vec::with_capacity(capacity), head: NIL, tail: NIL }
    }

    fn unlink(&mut self, i: usize) {
        let (prev, next) = (self.nodes[i].prev, self.nodes[i].next);
        if prev != NIL { self.nodes[prev].next = next } else { self.head = next }
        if next != NIL { self.nodes[next].prev = prev } else { self.tail = prev }
    }

    fn push_front(&mut self, i: usize) {
        self.nodes[i].prev = NIL;
        self.nodes[i].next = self.head;
        if self.head != NIL { self.nodes[self.head].prev = i } else { self.tail = i }
        self.head = i;
    }
}

fn main() {
    let mut lru = Lru::new(C);
    let (mut hits, mut misses, mut evictions, mut evsum) = (0u64, 0u64, 0u64, 0u64);
    let mut x: u64 = 7;
    for _ in 0..N {
        x = x * 48271 % 2147483647;
        let key = if x % 4 == 0 { (x / 4) % 1000000 } else { (x / 4) % 100000 };
        if let Some(&i) = lru.map.get(&key) {
            hits += 1;
            lru.nodes[i].count += 1;
            if lru.head != i {
                lru.unlink(i);
                lru.push_front(i);
            }
        } else {
            misses += 1;
            let slot = if lru.map.len() == C {
                let i = lru.tail;
                lru.unlink(i);
                let old = &lru.nodes[i];
                lru.map.remove(&old.key);
                evictions += 1;
                evsum = (evsum + old.key * old.count) % P;
                lru.nodes[i] = Node { key, count: 1, prev: NIL, next: NIL };
                i
            } else {
                lru.nodes.push(Node { key, count: 1, prev: NIL, next: NIL });
                lru.nodes.len() - 1
            };
            lru.map.insert(key, slot);
            lru.push_front(slot);
        }
    }
    let (mut check, mut rank, mut i) = (0u64, 0u64, lru.head);
    while i != NIL {
        rank += 1;
        check = (check + rank * (lru.nodes[i].key + lru.nodes[i].count)) % P;
        i = lru.nodes[i].next;
    }
    println!("hits {hits}\nmisses {misses}\nevictions {evictions}\nevsum {evsum}\ncheck {check}");
}
