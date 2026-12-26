// int64-bits: xorshift64 stream, SWAR popcount and bit reversal by hand (no
// Long.bitCount / Long.reverse), STEPS values.  Prints the sum of the counts
// and a hash of the reversals (h = h * 31 ^ reverse(x)), unsigned.
public class Main {
    static final long STEPS = 125_000_000L;

    static long xorshift(long x) {
        x ^= x << 13;
        x ^= x >>> 7;
        x ^= x << 17;
        return x;
    }

    static long popcount(long x) {
        long a = x - ((x >>> 1) & 0x5555555555555555L);
        long b = (a & 0x3333333333333333L) + ((a >>> 2) & 0x3333333333333333L);
        long c = (b + (b >>> 4)) & 0x0F0F0F0F0F0F0F0FL;
        return (c * 0x0101010101010101L) >>> 56;
    }

    static long reverse(long x) {
        x = ((x >>> 1) & 0x5555555555555555L) | ((x & 0x5555555555555555L) << 1);
        x = ((x >>> 2) & 0x3333333333333333L) | ((x & 0x3333333333333333L) << 2);
        x = ((x >>> 4) & 0x0F0F0F0F0F0F0F0FL) | ((x & 0x0F0F0F0F0F0F0F0FL) << 4);
        x = ((x >>> 8) & 0x00FF00FF00FF00FFL) | ((x & 0x00FF00FF00FF00FFL) << 8);
        x = ((x >>> 16) & 0x0000FFFF0000FFFFL) | ((x & 0x0000FFFF0000FFFFL) << 16);
        return (x >>> 32) | (x << 32);
    }

    public static void main(String[] args) {
        long x = 88172645463325252L, pop = 0, h = 0;
        for (long n = STEPS; n > 0; n--) {
            x = xorshift(x);
            pop += popcount(x);
            h = (h * 31) ^ reverse(x);
        }
        System.out.println(Long.toUnsignedString(pop) + " " + Long.toUnsignedString(h));
    }
}
