// quicksort: N Ints (x = x * 48271 % 2147483647 from 5, each x % 1e9)
// sorted in place by a hand-written quicksort: median of three, Hoare
// partition, insertion sort below 16 elements.  Then the first, median and
// last, the number of distinct values and the sum of (i + 1) * a[i] mod
// 1e9+7.  A long[].
public class Main {
    static final int N = 5000000;
    static final long P = 1000000007L;

    static void insertion(long[] a, int lo, int hi) {
        for (int k = lo + 1; k <= hi; k++) {
            long v = a[k];
            int m = k - 1;
            while (m >= lo && a[m] > v) { a[m + 1] = a[m]; m--; }
            a[m + 1] = v;
        }
    }

    static void swap(long[] a, int i, int j) { long t = a[i]; a[i] = a[j]; a[j] = t; }

    static void quicksort(long[] a, int lo, int hi) {
        if (hi - lo < 16) { insertion(a, lo, hi); return; }
        int mid = lo + (hi - lo) / 2;
        if (a[mid] < a[lo]) swap(a, lo, mid);
        if (a[hi] < a[lo]) swap(a, lo, hi);
        if (a[hi] < a[mid]) swap(a, mid, hi);
        long p = a[mid];
        int i = lo - 1, j = hi + 1;
        while (true) {
            do i++; while (a[i] < p);
            do j--; while (a[j] > p);
            if (i >= j) break;
            swap(a, i, j);
        }
        quicksort(a, lo, j);
        quicksort(a, j + 1, hi);
    }

    public static void main(String[] args) {
        long[] a = new long[N];
        long x = 5;
        for (int i = 0; i < N; i++) { x = x * 48271 % 2147483647; a[i] = x % 1000000000; }
        quicksort(a, 0, N - 1);
        int distinct = 1;
        long check = 0;
        for (int i = 0; i < N; i++) {
            if (i > 0 && a[i] != a[i - 1]) distinct++;
            check = (check + (i + 1) * a[i]) % P;
        }
        System.out.println("n " + N + "\nfirst " + a[0] + "\nmedian " + a[N / 2] + "\nlast " + a[N - 1] + "\ndistinct " + distinct + "\ncheck " + check);
    }
}
