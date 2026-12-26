// fannkuch: the benchmarks game's fannkuch-redux, sequential: every
// permutation of 0..N-1 (in the game's order), each one's flips counted;
// the checksum (flips added for even permutations, subtracted for odd) and
// the most flips.
public class Main {
    static final int N = 10;

    public static void main(String[] args) {
        int[] perm = new int[N], perm1 = new int[N], count = new int[N];
        int maxflips = 0, checksum = 0, permcount = 0, r = N;
        for (int i = 0; i < N; i++) perm1[i] = i;
        for (;;) {
            while (r != 1) { count[r - 1] = r; r--; }
            System.arraycopy(perm1, 0, perm, 0, N);
            int flips = 0;
            for (int k = perm[0]; k != 0; k = perm[0]) {
                for (int i = 0, j = k; i < j; i++, j--) { int t = perm[i]; perm[i] = perm[j]; perm[j] = t; }
                flips++;
            }
            maxflips = Math.max(maxflips, flips);
            checksum += permcount % 2 == 0 ? flips : -flips;
            for (;;) {
                if (r == N) {
                    System.out.println(checksum + "\nPfannkuchen(" + N + ") = " + maxflips);
                    return;
                }
                int perm0 = perm1[0];
                System.arraycopy(perm1, 1, perm1, 0, r);
                perm1[r] = perm0;
                if (--count[r] > 0) break;
                r++;
            }
            permcount++;
        }
    }
}
