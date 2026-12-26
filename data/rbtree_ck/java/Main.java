// rbtree_ck: the Perceus paper's rbtree-ck benchmark.  rbtree's red-black
// tree (Okasaki's insertion, as Koka's rbtree.kk writes it) from int keys
// to bools, the keys N-1, N-2, .., 0 inserted in that order (the value of
// key k is k % 10 == 0), but every FREQ-th tree made (the 0th, the
// FREQ-th, ..) kept in a list, newest first, so the old versions share
// nodes with the new ones and cannot be updated in place.  Prints the
// list's length, then the count of true values in its head (the newest
// kept) and in its last (the oldest).
// Immutable Node records (null the leaf), a new one built wherever the
// algorithm builds one; the kept list a cons list of records.

public class Main {
  static final int N = 1000000, FREQ = 10;
  static final boolean RED = false, BLACK = true;

  record Node(boolean c, Node l, int k, boolean v, Node r) {}

  record Cons(Node t, Cons next) {}

  interface Fn<B> { B apply(int k, boolean v, B acc); }

  static boolean isRed(Node t) { return t != null && t.c == RED; }

  static Node balanceLeft(Node l, int k, boolean v, Node r) {
    if (l == null) return null;
    Node x = l.l;
    if (x != null && x.c == RED)
      return new Node(RED, new Node(BLACK, x.l, x.k, x.v, x.r), l.k, l.v, new Node(BLACK, l.r, k, v, r));
    Node y = l.r;
    if (y != null && y.c == RED)
      return new Node(RED, new Node(BLACK, l.l, l.k, l.v, y.l), y.k, y.v, new Node(BLACK, y.r, k, v, r));
    return new Node(BLACK, new Node(RED, l.l, l.k, l.v, l.r), k, v, r);
  }

  static Node balanceRight(Node l, int k, boolean v, Node r) {
    if (r == null) return null;
    Node x = r.l;
    if (x != null && x.c == RED)
      return new Node(RED, new Node(BLACK, l, k, v, x.l), x.k, x.v, new Node(BLACK, x.r, r.k, r.v, r.r));
    Node y = r.r;
    if (y != null && y.c == RED)
      return new Node(RED, new Node(BLACK, l, k, v, r.l), r.k, r.v, new Node(BLACK, y.l, y.k, y.v, y.r));
    return new Node(BLACK, l, k, v, new Node(RED, r.l, r.k, r.v, r.r));
  }

  static Node ins(Node t, int k, boolean v) {
    if (t == null) return new Node(RED, null, k, v, null);
    if (t.c == RED) {
      if (k < t.k) return new Node(RED, ins(t.l, k, v), t.k, t.v, t.r);
      if (k == t.k) return new Node(RED, t.l, k, v, t.r);
      return new Node(RED, t.l, t.k, t.v, ins(t.r, k, v));
    }
    if (k < t.k) {
      if (isRed(t.l)) return balanceLeft(ins(t.l, k, v), t.k, t.v, t.r);
      return new Node(BLACK, ins(t.l, k, v), t.k, t.v, t.r);
    }
    if (k == t.k) return new Node(BLACK, t.l, k, v, t.r);
    if (isRed(t.r)) return balanceRight(t.l, t.k, t.v, ins(t.r, k, v));
    return new Node(BLACK, t.l, t.k, t.v, ins(t.r, k, v));
  }

  static Node setBlack(Node t) { return t == null ? t : new Node(BLACK, t.l, t.k, t.v, t.r); }

  static Node insert(Node t, int k, boolean v) { return isRed(t) ? setBlack(ins(t, k, v)) : ins(t, k, v); }

  static <B> B fold(Node t, B acc, Fn<B> f) {
    while (t != null) {
      acc = f.apply(t.k, t.v, fold(t.l, acc, f));
      t = t.r;
    }
    return acc;
  }

  static int count(Node t) { return fold(t, 0, (k, v, r) -> v ? r + 1 : r); }

  public static void main(String[] args) {
    Node t = null;
    Cons kept = null;
    for (int i = 0; i < N; i++) {
      int k = N - 1 - i;
      t = insert(t, k, k % 10 == 0);
      if (i % FREQ == 0) kept = new Cons(t, kept);
    }
    int length = 0;
    Cons last = kept;
    for (Cons c = kept; c != null; c = c.next) { length++; last = c; }
    System.out.println(length);
    System.out.println(count(kept.t));
    System.out.println(count(last.t));
  }
}
