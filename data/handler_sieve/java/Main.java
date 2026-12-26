// handler_sieve: the sum of the primes below N, each prime found adding a
// test in front of the others: a chain of LongPredicate lambdas, newest
// first, test(e) = e % p != 0 && old.test(e), the base always true.  Each
// candidate is asked of the newest test.
import java.util.function.LongPredicate;

public class Main {
    static final long N = 40000;

    static LongPredicate extend(long p, LongPredicate old) {
        return e -> e % p != 0 && old.test(e);
    }

    public static void main(String[] args) {
        LongPredicate test = e -> true;
        long a = 0;
        for (long i = 2; i < N; i++) {
            if (test.test(i)) {
                test = extend(i, test);
                a += i;
            }
        }
        System.out.println(a);
    }
}
