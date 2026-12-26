// lru_cache: an LRU cache of C entries from Int keys to a use count,
// driven by N accesses whose keys come from MINSTD (x = x * 48271 %
// 2147483647, from 7): r % 4 == 0 picks (r / 4) % 1000000, else
// (r / 4) % 100000.  A hit bumps the count and makes the entry the most
// recently used; a miss evicts the least recently used one when full
// (evsum += key * count) and inserts the key with count 1.  At the end
// check = sum over the entries, most recently used first, of
// (rank + 1) * (key + count), mod P.
// A HashMap<Integer, Node> over a doubly linked list of Node objects (head
// the most recent, tail the least).
import java.util.HashMap;

public class Main {
  static final int C = 200000;
  static final int N = 10000000;
  static final long P = 1000000007L;

  static final class Node {
    final int key;
    long count;
    Node prev, next;

    Node(int key) {
      this.key = key;
      this.count = 1;
    }
  }

  static final class Lru {
    final HashMap<Integer, Node> map = new HashMap<>();
    Node head, tail;

    void unlink(Node n) {
      if (n.prev != null) n.prev.next = n.next; else head = n.next;
      if (n.next != null) n.next.prev = n.prev; else tail = n.prev;
    }

    void pushFront(Node n) {
      n.prev = null;
      n.next = head;
      if (head != null) head.prev = n; else tail = n;
      head = n;
    }
  }

  public static void main(String[] args) {
    Lru lru = new Lru();
    long hits = 0, misses = 0, evictions = 0, evsum = 0;
    long x = 7;
    for (int i = 0; i < N; i++) {
      x = x * 48271 % 2147483647;
      int key = (int) (x % 4 == 0 ? (x / 4) % 1000000 : (x / 4) % 100000);
      Node n = lru.map.get(key);
      if (n != null) {
        hits++;
        n.count++;
        if (n != lru.head) {
          lru.unlink(n);
          lru.pushFront(n);
        }
      } else {
        misses++;
        if (lru.map.size() == C) {
          Node old = lru.tail;
          lru.unlink(old);
          lru.map.remove(old.key);
          evictions++;
          evsum = (evsum + old.key * old.count) % P;
        }
        n = new Node(key);
        lru.map.put(key, n);
        lru.pushFront(n);
      }
    }
    long check = 0, rank = 0;
    for (Node n = lru.head; n != null; n = n.next) {
      rank++;
      check = (check + rank * (n.key + n.count)) % P;
    }
    System.out.println("hits " + hits + "\nmisses " + misses + "\nevictions " + evictions + "\nevsum " + evsum + "\ncheck " + check);
  }
}
