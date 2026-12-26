// int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix);
// long wraps, >> is the arithmetic shift.
public class Main {
    static final long STEPS = 200_000_000L;

    static long mix(long x, long acc, long n) {
        while (n > 0) {
            long y = x * 6364136223846793005L + 1442695040888963407L;
            acc ^= y >> 29;
            x = y;
            n--;
        }
        return x + acc;
    }

    public static void main(String[] args) {
        System.out.println(mix(1, 0, STEPS));
    }
}
