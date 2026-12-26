// lru_cache: an LRU cache of C entries from Int keys to a use count,
// driven by N accesses whose keys come from MINSTD (x = x * 48271 %
// 2147483647, from 7): r % 4 == 0 picks (r / 4) % 1000000, else
// (r / 4) % 100000.  A hit bumps the count and makes the entry the most
// recently used; a miss evicts the least recently used one when full
// (evsum += key * count) and inserts the key with count 1.  At the end
// check = sum over the entries, most recently used first, of
// (rank + 1) * (key + count), mod P.
// A Dictionary<Int, Node> over a doubly linked list of final class
// nodes: next is a strong reference, prev a weak one (so the list holds
// no retain cycle); unlinking and relinking reassign references (ARC).
let capacity = 200000
let n = 10000000
let p = 1000000007

final class Node {
  let key: Int
  var count: Int
  weak var prev: Node?
  var next: Node?

  init(key: Int) {
    self.key = key
    self.count = 1
  }
}

final class LRUCache {
  private(set) var nodes: [Int: Node] = [:]
  private(set) var head: Node?  // most recently used
  private var tail: Node?  // least recently used

  var count: Int { nodes.count }

  private func unlink(_ node: Node) {
    if let prev = node.prev { prev.next = node.next } else { head = node.next }
    if let next = node.next { next.prev = node.prev } else { tail = node.prev }
    node.prev = nil
    node.next = nil
  }

  private func pushFront(_ node: Node) {
    node.next = head
    if let head = head { head.prev = node } else { tail = node }
    head = node
  }

  // (true on a hit)
  func touch(_ key: Int) -> Bool {
    guard let node = nodes[key] else { return false }
    node.count += 1
    if node !== head {
      unlink(node)
      pushFront(node)
    }
    return true
  }

  func evict() -> Node? {
    guard let old = tail else { return nil }
    unlink(old)
    nodes[old.key] = nil
    return old
  }

  func insert(_ key: Int) {
    let node = Node(key: key)
    nodes[key] = node
    pushFront(node)
  }
}

let cache = LRUCache()
var hits = 0, misses = 0, evictions = 0, evsum = 0
var x = 7
for _ in 0..<n {
  x = x * 48271 % 2147483647
  let key = x % 4 == 0 ? (x / 4) % 1000000 : (x / 4) % 100000
  if cache.touch(key) {
    hits += 1
  } else {
    misses += 1
    if cache.count == capacity, let old = cache.evict() {
      evictions += 1
      evsum = (evsum + old.key * old.count) % p
    }
    cache.insert(key)
  }
}

var check = 0, rank = 0
var node = cache.head
while let current = node {
  rank += 1
  check = (check + rank * (current.key + current.count)) % p
  node = current.next
}
print("hits \(hits)\nmisses \(misses)\nevictions \(evictions)\nevsum \(evsum)\ncheck \(check)")
