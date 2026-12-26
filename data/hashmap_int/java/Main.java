// hashmap_int: java.util.HashMap<Integer, Integer> (not presized), the
// sum kept in a long.
import java.util.HashMap;

public class Main {
    static final int N = 4_000_000;

    public static void main(String[] args) {
        HashMap<Integer, Integer> m = new HashMap<>();
        long x = 42;
        for (int i = 0; i < N; i++) {
            x = x * 48271 % 2147483647;
            m.put((int) (x % (2 * N)), i);
        }
        int size = m.size();
        long hits = 0, sum = 0;
        for (int i = 0; i < N; i++) {
            x = x * 48271 % 2147483647;
            Integer v = m.get((int) (x % (2 * N)));
            if (v != null) { hits++; sum += v; }
        }
        long deleted = 0;
        for (int i = 0; i < N / 2; i++) {
            x = x * 48271 % 2147483647;
            if (m.remove((int) (x % (2 * N))) != null) deleted++;
        }
        System.out.println("size " + size + "\nhits " + hits + "\nsum " + sum
            + "\ndeleted " + deleted + "\nleft " + m.size());
    }
}
