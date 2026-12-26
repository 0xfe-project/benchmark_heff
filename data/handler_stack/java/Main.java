// handler_stack: the reader, the writer and the state are a context object
// passed along; the exception a Thrown (checked) thrown by guarded and
// caught by step.
public class Main {
    static final long N = 30_000_000L;

    static final class Ctx {
        long k, state, told;

        Ctx(long k, long state, long told) {
            this.k = k; this.state = state; this.told = told;
        }
    }

    static final class Thrown extends Exception {
        final long v;

        Thrown(long v) {
            super("thrown");
            this.v = v;
        }
    }

    static long guarded(long s2) throws Thrown {
        if (s2 % 13 == 0) throw new Thrown(s2);
        return 1;
    }

    static long step(Ctx c, long i) {
        long s2 = (c.state * c.k + i) % 1000003;
        c.state = s2;
        if (s2 % 10 == 0) c.told += s2;
        try {
            return guarded(s2);
        } catch (Thrown t) {
            return -(t.v % 5);
        }
    }

    public static void main(String[] args) {
        Ctx c = new Ctx(7, 1, 0);
        long acc = 0;
        for (long i = 0; i < N; i++) acc += step(c, i);
        System.out.println("acc " + acc + "\nstate " + c.state + "\ntold " + c.told);
    }
}
