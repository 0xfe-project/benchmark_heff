// persistent_map: a persistent (immutable, path-copying) AVL map from long
// to long, written here (the JDK has no persistent map): records as nodes.
// 300k inserts of MINSTD keys x % 1M (x = x * 48271 % 2147483647, from
// 42), the version kept, then 150k deletes; 300k more keys looked up in
// both versions.  Prints both sizes, both hit counts and the sum of the
// last version's values.
public class Main {
    static final int N = 300000;

    record T(long k, long v, int h, T l, T r) {}

    static int height(T t) { return t == null ? 0 : t.h(); }

    static T node(T l, long k, long v, T r) { return new T(k, v, Math.max(height(l), height(r)) + 1, l, r); }

    static T bal(T l, long k, long v, T r) {
        int hl = height(l), hr = height(r);
        if (hl > hr + 1) {
            if (height(l.l()) >= height(l.r())) return node(l.l(), l.k(), l.v(), node(l.r(), k, v, r));
            return node(node(l.l(), l.k(), l.v(), l.r().l()), l.r().k(), l.r().v(), node(l.r().r(), k, v, r));
        }
        if (hr > hl + 1) {
            if (height(r.r()) >= height(r.l())) return node(node(l, k, v, r.l()), r.k(), r.v(), r.r());
            return node(node(l, k, v, r.l().l()), r.l().k(), r.l().v(), node(r.l().r(), r.k(), r.v(), r.r()));
        }
        return node(l, k, v, r);
    }

    static T insert(T t, long k, long v) {
        if (t == null) return node(null, k, v, null);
        if (k < t.k()) return bal(insert(t.l(), k, v), t.k(), t.v(), t.r());
        if (k > t.k()) return bal(t.l(), t.k(), t.v(), insert(t.r(), k, v));
        return node(t.l(), k, v, t.r());
    }

    static T removeMin(T t) {
        if (t.l() == null) return t.r();
        return bal(removeMin(t.l()), t.k(), t.v(), t.r());
    }

    static T delete(T t, long k) {
        if (t == null) return null;
        if (k < t.k()) return bal(delete(t.l(), k), t.k(), t.v(), t.r());
        if (k > t.k()) return bal(t.l(), t.k(), t.v(), delete(t.r(), k));
        if (t.l() == null) return t.r();
        if (t.r() == null) return t.l();
        T m = t.r();
        while (m.l() != null) m = m.l();
        return bal(t.l(), m.k(), m.v(), removeMin(t.r()));
    }

    static boolean member(T t, long k) {
        while (t != null) {
            if (k < t.k()) t = t.l();
            else if (k > t.k()) t = t.r();
            else return true;
        }
        return false;
    }

    static long size, sum;

    static void fold(T t) {
        for (; t != null; t = t.r()) {
            fold(t.l());
            size++;
            sum += t.v();
        }
    }

    public static void main(String[] args) {
        long x = 42;
        T m = null;
        for (int i = 0; i < N; i++) { x = x * 48271 % 2147483647; m = insert(m, x % 1000000, i); }
        T v1 = m;
        for (int i = 0; i < N / 2; i++) { x = x * 48271 % 2147483647; m = delete(m, x % 1000000); }
        long h1 = 0, h2 = 0;
        for (int i = 0; i < N; i++) {
            x = x * 48271 % 2147483647;
            if (member(v1, x % 1000000)) h1++;
            if (member(m, x % 1000000)) h2++;
        }
        fold(v1);
        long s1 = size;
        size = 0;
        sum = 0;
        fold(m);
        System.out.println("size1 " + s1 + " size2 " + size + " hits1 " + h1 + " hits2 " + h2 + " sum " + sum);
    }
}
