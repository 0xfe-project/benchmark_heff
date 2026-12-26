// product_early: the product of a list [N, N-1, ..., 1, 0] (an immutable
// cons list of records, built once) by non-tail recursion, abandoned at the
// 0: done(0) is a Done (a checked exception carrying the value, its stack
// trace filled in per throw) thrown from N frames deep and caught.  R times,
// each answer plus r summed.
public class Main {
    static final long N = 10000;
    static final long R = 10000;

    record Cons(long head, Cons tail) {}

    static final class Done extends Exception {
        final long v;

        Done(long v) {
            super("done");
            this.v = v;
        }
    }

    static long product(Cons xs) throws Done {
        if (xs == null) return 1;
        if (xs.head() == 0) throw new Done(0);
        return xs.head() * product(xs.tail());
    }

    public static void main(String[] args) {
        Cons xs = null;
        for (long i = 0; i <= N; i++) xs = new Cons(i, xs);
        long total = 0;
        for (long r = 0; r < R; r++) {
            long v;
            try {
                v = product(xs);
            } catch (Done d) {
                v = d.v;
            }
            total += v + r;
        }
        System.out.println(total);
    }
}
