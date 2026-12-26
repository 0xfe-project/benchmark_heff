// opt_floats: an OptionalDouble and an Either (a sealed interface of two
// records, Left(long) and Right(double)), made each step and taken apart at
// once by pattern matching.  long arithmetic wraps.
import java.util.OptionalDouble;

public class Main {
    static final long STEPS = 50_000_000L;

    sealed interface Either permits Left, Right {}
    record Left(long n) implements Either {}
    record Right(double f) implements Either {}

    static long next(long x) {
        return x * 6364136223846793005L + 1442695040888963407L;
    }

    static OptionalDouble ratio(long i) {
        if (i % 7 == 0) return OptionalDouble.empty();
        return OptionalDouble.of((double) (i % 1000) / (double) (i % 7));
    }

    static Either pick(long x, long i) {
        if (i % 3 == 0) return new Left(x);
        return new Right((double) (i % 512) * 0.25);
    }

    public static void main(String[] args) {
        long x = 1, ints = 0, nothings = 0;
        double floats = 0.0;
        for (long i = 0; i < STEPS; i++) {
            x = next(x);
            Either e = pick(x, i);
            OptionalDouble m = ratio(i);
            if (e instanceof Left(long n)) ints ^= n;
            floats = floats + m.orElse(0.0);
            if (e instanceof Right(double f)) floats = floats + f;
            if (m.isEmpty()) nothings++;
        }
        System.out.println("check " + ints + " " + (long) Math.floor(floats) + " " + nothings);
    }
}
