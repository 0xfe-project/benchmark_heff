// exn_loop: validate throws a Failure (a checked exception carrying the
// code) when i % 3 == 0; the caller catches it.
public class Main {
    static final long N = 200_000_000L;

    static final class Failure extends Exception {
        final long code;

        Failure(long code) {
            super("failure");
            this.code = code;
        }
    }

    static long validate(long i) throws Failure {
        if (i % 3 == 0) throw new Failure(i % 7);
        return i % 1000;
    }

    public static void main(String[] args) {
        long acc = 0;
        for (long i = 0; i < N; i++) {
            long v;
            try {
                v = validate(i);
            } catch (Failure e) {
                v = -e.code;
            }
            acc += v;
        }
        System.out.println("sum " + acc);
    }
}
