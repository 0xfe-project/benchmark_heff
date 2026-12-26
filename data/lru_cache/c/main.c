// lru_cache: an LRU cache of C entries from Int keys to a use count,
// driven by N accesses whose keys come from MINSTD (x = x * 48271 %
// 2147483647, from 7): r % 4 == 0 picks (r / 4) % 1000000, else
// (r / 4) % 100000.  A hit bumps the count and makes the entry the most
// recently used; a miss evicts the least recently used one when full
// (evsum += key * count) and inserts the key with count 1.  At the end
// check = sum over the entries, most recently used first, of
// (rank + 1) * (key + count), mod P.
// A chained hash table of malloc'd nodes that are also an intrusive
// doubly linked list (head = most recent, tail = least); a node is freed
// when it is evicted.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define CAP 200000
#define N 10000000
#define P 1000000007
#define BUCKETS (1 << 18)

typedef struct Node Node;
struct Node {
  int64_t key, count;
  Node *prev, *next;  // the recency list
  Node *chain;        // the bucket's chain
};

static Node *buckets[BUCKETS];
static Node *head, *tail;  // most and least recently used
static int64_t size;

static uint32_t bucket_of(int64_t key) { return (uint32_t)(((uint64_t)key * 0x9E3779B97F4A7C15ull) >> 46); }

static Node *find(int64_t key) {
  for (Node *n = buckets[bucket_of(key)]; n; n = n->chain)
    if (n->key == key) return n;
  return NULL;
}

static void unlink_node(Node *n) {
  if (n->prev) n->prev->next = n->next; else head = n->next;
  if (n->next) n->next->prev = n->prev; else tail = n->prev;
}

static void push_front(Node *n) {
  n->prev = NULL;
  n->next = head;
  if (head) head->prev = n; else tail = n;
  head = n;
}

static void unchain(Node *n) {
  Node **p = &buckets[bucket_of(n->key)];
  while (*p != n) p = &(*p)->chain;
  *p = n->chain;
}

static int64_t x = 7;
static int64_t next_rand(void) { return x = x * 48271 % 2147483647; }

int main(void) {
  int64_t hits = 0, misses = 0, evictions = 0, evsum = 0;
  for (int64_t i = 0; i < N; i++) {
    int64_t r = next_rand();
    int64_t key = r % 4 == 0 ? (r / 4) % 1000000 : (r / 4) % 100000;
    Node *n = find(key);
    if (n) {
      hits++;
      n->count++;
      if (n != head) { unlink_node(n); push_front(n); }
    } else {
      misses++;
      if (size == CAP) {
        Node *old = tail;
        unlink_node(old);
        unchain(old);
        evictions++;
        evsum = (evsum + old->key * old->count) % P;
        free(old);
        size--;
      }
      n = malloc(sizeof *n);
      n->key = key;
      n->count = 1;
      uint32_t b = bucket_of(key);
      n->chain = buckets[b];
      buckets[b] = n;
      push_front(n);
      size++;
    }
  }
  int64_t check = 0, rank = 0;
  for (Node *n = head; n; n = n->next) {
    rank++;
    check = (check + rank * (n->key + n->count)) % P;
  }
  printf("hits %lld\nmisses %lld\nevictions %lld\nevsum %lld\ncheck %lld\n", (long long)hits, (long long)misses,
         (long long)evictions, (long long)evsum, (long long)check);
  return 0;
}
