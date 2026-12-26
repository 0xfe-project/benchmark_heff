// edit_distance: the Levenshtein distance of two strings of L letters of
// "acgt" (each letter x % 4 of a MINSTD stream, x = x * 48271 % 2147483647,
// from 1 and from 2), by the dynamic programming table kept as two rows.
public class Main {
    static final int L = 15000;

    static String letters(long x) {
        StringBuilder b = new StringBuilder(L);
        for (int i = 0; i < L; i++) {
            x = x * 48271 % 2147483647;
            b.append("acgt".charAt((int) (x % 4)));
        }
        return b.toString();
    }

    public static void main(String[] args) {
        String s = letters(1), t = letters(2);
        int[] prev = new int[L + 1], cur = new int[L + 1];
        for (int j = 0; j <= L; j++) prev[j] = j;
        for (int i = 1; i <= L; i++) {
            cur[0] = i;
            char si = s.charAt(i - 1);
            for (int j = 1; j <= L; j++) {
                int d = prev[j - 1] + (si != t.charAt(j - 1) ? 1 : 0);
                cur[j] = Math.min(d, Math.min(prev[j] + 1, cur[j - 1] + 1));
            }
            int[] tmp = prev; prev = cur; cur = tmp;
        }
        System.out.println("distance " + prev[L]);
    }
}
