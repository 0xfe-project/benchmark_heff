// generator: each generator a LongStream's PrimitiveIterator.OfLong (lazy,
// pulled one value at a time), the two pulled side by side.
import java.util.PrimitiveIterator;
import java.util.stream.LongStream;

public class Main {
    static final long N = 80_000_000L;

    static PrimitiveIterator.OfLong squares() {
        return LongStream.range(0, N).map(i -> (i * i) % 1000).iterator();
    }

    static PrimitiveIterator.OfLong randoms() {
        return LongStream.iterate(42, x -> x * 48271 % 2147483647).skip(1).limit(N).map(x -> x % 1000).iterator();
    }

    public static void main(String[] args) {
        PrimitiveIterator.OfLong a = squares(), b = randoms();
        long sum = 0, above = 0;
        while (a.hasNext() && b.hasNext()) {
            long x = a.nextLong(), y = b.nextLong();
            sum += x * y;
            if (x > y) above++;
        }
        System.out.println("sum " + sum + "\nabove " + above);
    }
}
