// map_str: java.util.TreeMap<String, Long> (a red-black tree, the JDK's
// ordered map), keys "k<decimal>" (String.compareTo).
import java.util.TreeMap;

public class Main {
    static final long N = 1_000_000L;

    public static void main(String[] args) {
        TreeMap<String, Long> m = new TreeMap<>();
        long x = 42;
        for (long i = 0; i < N; i++) {
            x = x * 48271 % 2147483647;
            m.put("k" + (x % (2 * N)), i);
        }
        long hits = 0, sum = 0;
        for (long i = 0; i < N; i++) {
            x = x * 48271 % 2147483647;
            Long f = m.get("k" + (x % (2 * N)));
            if (f != null) { hits++; sum += f; }
        }
        System.out.println("size " + m.size() + "\nhits " + hits + "\nsum " + sum);
    }
}
