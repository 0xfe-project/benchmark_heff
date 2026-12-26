// dynarray: java.util.ArrayList<Integer> (the JDK's growable array, boxed
// elements), grown by add (no presizing), popped by removeLast.
import java.util.ArrayList;

public class Main {
    static final int N = 20_000_000;

    public static void main(String[] args) {
        ArrayList<Integer> a = new ArrayList<>();
        for (long i = 0; i < N; i++) a.add((int) (i * 2654435761L % 1000003));
        for (int i = 1; i < a.size(); i++) a.set(i, (a.get(i) + a.get(i - 1)) % 1000003);
        long x = 7, reads = 0;
        for (int i = 0; i < N; i++) {
            x = x * 48271 % 2147483647;
            reads += a.get((int) (x % a.size()));
        }
        long popped = 0;
        while (a.size() > N / 2) popped += a.removeLast();
        System.out.println("len " + a.size() + "\nreads " + reads + "\npopped " + popped
            + "\nlast " + a.get(a.size() - 1));
    }
}
