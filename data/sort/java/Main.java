// sort: the library's sorts (Arrays.sort of an int[] and of a String[],
// List.sort with a Comparator) of 1M ints, 300k strings ("s" and a number,
// by UTF-16 units = bytes here) and 500k records (by key, then id
// descending), all drawn from one MINSTD stream (x = x * 48271 %
// 2147483647, from 42).  Each sorted sequence's checksum: the sum of
// (rank + 1) * value mod 1e9+7 (a string's value its number, a record's
// its id).
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;

public class Main {
    static final long M = 1000000007L;
    static long x = 42;

    static long next() { return x = x * 48271 % 2147483647; }

    record Rec(int key, int id) {}

    public static void main(String[] args) {
        int[] ints = new int[1000000];
        for (int i = 0; i < ints.length; i++) ints[i] = (int) next();
        String[] strs = new String[300000];
        for (int i = 0; i < strs.length; i++) strs[i] = "s" + next();
        ArrayList<Rec> recs = new ArrayList<>(500000);
        for (int i = 0; i < 500000; i++) recs.add(new Rec((int) (next() % 1000), i));
        Arrays.sort(ints);
        Arrays.sort(strs);
        recs.sort(Comparator.comparingInt(Rec::key).thenComparing(Comparator.comparingInt(Rec::id).reversed()));
        long ci = 0, cs = 0, cr = 0;
        for (int i = 0; i < ints.length; i++) ci = (ci + (i + 1L) * ints[i]) % M;
        for (int i = 0; i < strs.length; i++) cs = (cs + (i + 1L) * Long.parseLong(strs[i], 1, strs[i].length(), 10)) % M;
        for (int i = 0; i < recs.size(); i++) cr = (cr + (i + 1L) * recs.get(i).id()) % M;
        System.out.println("ints " + ci + "\nstrings " + cs + "\nrecords " + cr);
    }
}
