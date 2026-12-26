// binary_trees: a tree is a T object, a leaf one with null children; the
// garbage left to the JVM's GC.
public class Main {
    static final int MAXDEPTH = 18;

    record T(T l, T r) {}

    static T make(int d) {
        return d == 0 ? new T(null, null) : new T(make(d - 1), make(d - 1));
    }

    static long check(T t) {
        return t.l() == null ? 1 : 1 + check(t.l()) + check(t.r());
    }

    public static void main(String[] args) {
        int max = MAXDEPTH;
        StringBuilder out = new StringBuilder();
        out.append("stretch tree of depth " + (max + 1) + "\t check: " + check(make(max + 1)) + "\n");
        T longlived = make(max);
        for (int d = 4; d <= max; d += 2) {
            long iters = 1L << (max - d + 4), c = 0;
            for (long i = 0; i < iters; i++) c += check(make(d));
            out.append(iters + "\t trees of depth " + d + "\t check: " + c + "\n");
        }
        out.append("long lived tree of depth " + max + "\t check: " + check(longlived) + "\n");
        System.out.print(out);
    }
}
