// resume_nontail: what the handler does after each resumption, written
// direct: run(i) = if i == 0 then 10 else operator(i, run(i - 1)), plain
// non-tail recursion N deep; R runs, at depths N + r % 7, summed.
public class Main {
    static final long N = 10000;
    static final long R = 20000;

    static long operator(long x, long y) {
        return Math.abs(x - 503 * y + 37) % 1009;
    }

    static long run(long i) {
        if (i == 0) return 10;
        return operator(i, run(i - 1));
    }

    public static void main(String[] args) {
        long total = 0;
        for (long r = 0; r < R; r++) total += run(N + r % 7);
        System.out.println(total);
    }
}
