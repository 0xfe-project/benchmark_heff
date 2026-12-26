// int-int64-mixed: an int counter hashed into a long (FNV-1a style,
// h = (h ^ i) * prime, wrapping), bits of the hash added back to a long sum.
public class Main {
    static final long STEPS = 200_000_000L;

    public static void main(String[] args) {
        long h = -3750763034362895579L, acc = 0;
        for (long i = 0; i < STEPS; i++) {
            h = (h ^ i) * 1099511628211L;
            long lo = (h >> 20) & 1023;
            acc = acc + lo + i % 7;
        }
        System.out.println(acc + " " + h);
    }
}
