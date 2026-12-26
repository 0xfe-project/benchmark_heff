// primes: the primes below N counted by a sieve of Eratosthenes over a
// byte for each number (1, perhaps prime): for each p from 2 while
// p * p < N whose byte is still 1, its multiples from p * p crossed off;
// then the bytes from 2 on counted.
import java.util.Arrays;

public class Main {
    static final int LIMIT = 5_000_000;

    public static void main(String[] args) {
        byte[] sieve = new byte[LIMIT];
        Arrays.fill(sieve, (byte) 1);
        for (long p = 2; p * p < LIMIT; p++)
            if (sieve[(int) p] != 0)
                for (long j = p * p; j < LIMIT; j += p) sieve[(int) j] = 0;
        long acc = 0;
        for (int i = 2; i < LIMIT; i++) acc += sieve[i];
        System.out.println(acc);
    }
}
