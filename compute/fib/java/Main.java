// fib: the doubly recursive Fibonacci, fib N.
public class Main {
    static final long N = 40;

    static long fib(long k) {
        return k < 2 ? k : fib(k - 1) + fib(k - 2);
    }

    public static void main(String[] args) {
        System.out.println(fib(N));
    }
}
