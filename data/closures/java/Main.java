// closures: R rounds; each makes K fresh closures (LongUnaryOperator
// lambdas capturing j and r) in an array, threads x through them,
// composes them into one g (lambdas capturing lambdas) and adds g(r) to
// the total.
import java.util.function.LongUnaryOperator;

public class Main {
    static final int K = 1000;
    static final int R = 20000;
    static final long M = 1000003;

    static LongUnaryOperator affine(long j, long r) {
        return v -> (v * (j % 7 + 1) + j + r) % M;
    }

    static LongUnaryOperator compose(LongUnaryOperator f, LongUnaryOperator g) {
        return v -> f.applyAsLong(g.applyAsLong(v));
    }

    public static void main(String[] args) {
        long x = 1, total = 0;
        for (long r = 0; r < R; r++) {
            LongUnaryOperator[] fs = new LongUnaryOperator[K];
            for (int j = 0; j < K; j++) fs[j] = affine(j, r);
            for (LongUnaryOperator f : fs) x = f.applyAsLong(x);
            LongUnaryOperator g = v -> v;
            for (LongUnaryOperator f : fs) g = compose(f, g);
            total = (total + g.applyAsLong(r)) % M;
        }
        System.out.println("x " + x + "\ntotal " + total);
    }
}
