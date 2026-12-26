// state_count: the state is a local variable.
public class Main {
    static final long N = 80_000_000L;

    public static void main(String[] args) {
        long s = 1;
        for (long i = 0; i < N; i++) s = (s * 31 + i) % 1000003;
        System.out.println("state " + s);
    }
}
