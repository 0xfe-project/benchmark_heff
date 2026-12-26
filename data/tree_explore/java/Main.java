// tree_explore: every root-to-leaf path of a tree of depth N (its subtrees
// shared, make(n) = Node(t, n, t) with t = make(n-1)) walked depth first,
// left (true) first, the direct version of the choose/get/put program: at
// each node the state s becomes operator(s, v), not restored when the walk
// backtracks; a leaf gives the state, and each node maps what its subtree
// gave by operator(v, x).  The results are collected into one growable
// long[] (doubled when full; each node mapping its subtree's range in
// place); its maximum is the state the next of 10 rounds starts from.
public class Main {
  static final int N = 21;

  record Node(Node l, long v, Node r) {} // null is a Leaf

  static long operator(long x, long y) { return Math.abs(x - 503 * y + 37) % 1009; }

  static Node make(long k) {
    if (k == 0) return null;
    Node t = make(k - 1);
    return new Node(t, k, t);
  }

  static long state;
  static long[] out;
  static int len;

  static void explore(Node t) {
    if (t == null) {
      if (len == out.length) out = java.util.Arrays.copyOf(out, out.length * 2);
      out[len++] = state;
      return;
    }
    for (boolean b : new boolean[] {true, false}) {
      int start = len;
      state = operator(state, t.v());
      explore(b ? t.l() : t.r());
      for (int i = start; i < len; i++) out[i] = operator(t.v(), out[i]);
    }
  }

  public static void main(String[] args) {
    Node tree = make(N);
    state = 0;
    for (int round = 0; round < 10; round++) {
      out = new long[16];
      len = 0;
      explore(tree);
      long m = out[0];
      for (int i = 1; i < len; i++) if (out[i] > m) m = out[i];
      state = m;
    }
    System.out.println(state);
  }
}
