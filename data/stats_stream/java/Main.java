// stats_stream: N MINSTD samples folded into running statistics: a Stats
// object whose fields are updated in place, a CatStats[] array, a long[]
// histogram, and an ArrayDeque<Long> for the sliding window (boxed values,
// what a typical Java programmer reaches for).
import java.util.ArrayDeque;

public class Main {
    static final int N = 100_000_000;
    static final int W = 1000;
    static final long P = 1_000_000_007L;

    static final class Stats {
        long count, total, sumsq, minv = 10000, maxv = -1, run, longest, lastv = -1;

        void add(long v) {
            count++;
            total += v;
            sumsq = (sumsq + v * v) % P;
            minv = Math.min(minv, v);
            maxv = Math.max(maxv, v);
            run = v > lastv ? run + 1 : 1;
            longest = Math.max(longest, run);
            lastv = v;
        }
    }

    static final class CatStats {
        long n, sum, maxv = -1;

        void add(long v) {
            n++;
            sum += v;
            maxv = Math.max(maxv, v);
        }
    }

    public static void main(String[] args) {
        Stats st = new Stats();
        CatStats[] cats = new CatStats[16];
        for (int c = 0; c < 16; c++) cats[c] = new CatStats();
        long[] hist = new long[100];
        ArrayDeque<Long> window = new ArrayDeque<>(W);
        long wsum = 0, wtotal = 0, wmax = 0;
        long x = 3;
        for (int i = 0; i < N; i++) {
            x = x * 48271 % 2147483647;
            long v = x % 10000;
            int c = (int) (x / 10000 % 16);
            st.add(v);
            cats[c].add(v);
            hist[(int) (v / 100)]++;
            if (window.size() == W) wsum -= window.removeFirst();
            window.addLast(v);
            wsum += v;
            if (window.size() == W) {
                wtotal = (wtotal + wsum) % P;
                wmax = Math.max(wmax, wsum);
            }
        }
        long k = 0;
        for (int c = 0; c < 16; c++) k = (k + (c + 1) * ((cats[c].n + cats[c].sum % P + cats[c].maxv) % P)) % P;
        long h = 0;
        for (int b = 0; b < 100; b++) h = (h + (b + 1) * hist[b]) % P;
        System.out.print("count " + st.count + "\ntotal " + st.total + "\nsumsq " + st.sumsq + "\nmin " + st.minv
                + "\nmax " + st.maxv + "\nlongest " + st.longest + "\ncats " + k + "\nhist " + h
                + "\nwtotal " + wtotal + "\nwmax " + wmax + "\n");
    }
}
