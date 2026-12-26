// int64_tree: an unbalanced binary search tree of long keys, Node objects
// inserted into in place.  long arithmetic wraps.
public class Main {
    static final int COUNT = 1_000_000;

    static final class Node {
        Node l, r;
        final long k;

        Node(long k) { this.k = k; }
    }

    static long next(long x) {
        return x * 6364136223846793005L + 1442695040888963407L;
    }

    static Node insert(Node root, long k) {
        if (root == null) return new Node(k);
        Node t = root;
        for (;;) {
            if (k < t.k) {
                if (t.l == null) { t.l = new Node(k); return root; }
                t = t.l;
            } else if (t.k < k) {
                if (t.r == null) { t.r = new Node(k); return root; }
                t = t.r;
            } else return root;
        }
    }

    static boolean member(Node t, long k) {
        while (t != null) {
            if (k < t.k) t = t.l;
            else if (t.k < k) t = t.r;
            else return true;
        }
        return false;
    }

    static long sum(long acc, Node t) {
        while (t != null) {
            acc = sum(acc, t.l) + t.k;
            t = t.r;
        }
        return acc;
    }

    static long found(Node t, long x) {
        long n = 0;
        for (int i = 0; i < COUNT; i++) {
            x = next(x);
            if (member(t, x)) n++;
        }
        return n;
    }

    public static void main(String[] args) {
        Node t = null;
        long x = 1;
        for (int i = 0; i < COUNT; i++) {
            x = next(x);
            t = insert(t, x);
        }
        long hits = found(t, 1) + found(t, 2);
        System.out.println("check " + hits + " " + sum(0, t));
    }
}
