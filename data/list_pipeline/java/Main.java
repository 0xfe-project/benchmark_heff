// list_pipeline: each stage a fresh long[] (LongStream stages, each
// toArray()ed), summed.
import java.util.Arrays;
import java.util.stream.LongStream;

public class Main {
    static final int N = 1_000_000;
    static final int ROUNDS = 100;

    public static void main(String[] args) {
        long total = 0;
        for (long r0 = 0; r0 < ROUNDS; r0++) {
            final long r = r0;
            long[] xs = LongStream.range(0, N).toArray();
            long[] ys = Arrays.stream(xs).map(x -> (x * x + r) % 1000003).toArray();
            long[] zs = Arrays.stream(ys).filter(y -> y % 3 != 0).toArray();
            long[] ws = Arrays.stream(zs).map(z -> z * 2 + 1).toArray();
            total += Arrays.stream(ws).sum() + zs.length;
        }
        System.out.println("total " + total);
    }
}
