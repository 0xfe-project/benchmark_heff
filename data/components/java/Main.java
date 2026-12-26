// components: a pipeline of K components of six kinds behind one
// Component interface (a class per kind; Threshold's onFire a LongConsumer
// lambda capturing the one shared Stats, Map's f a LongUnaryOperator
// lambda capturing a and b), T ticks of a MINSTD value pushed through it.
import java.util.ArrayList;
import java.util.List;
import java.util.function.LongConsumer;
import java.util.function.LongUnaryOperator;

public class Main {
    static final int K = 1000;
    static final int T = 100000;
    static final long M = 1000003;

    static long seed = 11;

    static long next() {
        seed = seed * 48271 % 2147483647;
        return seed;
    }

    static final class Stats {
        long fired = 0;
        long firedSum = 0;
    }

    interface Component {
        long step(long x);
    }

    static final class Counter implements Component {
        private long n = 0;

        public long step(long x) {
            n += 1;
            return (x + n) % M;
        }
    }

    static final class Scale implements Component {
        private final long a;

        Scale(long a) { this.a = a; }

        public long step(long x) { return x * a % M; }
    }

    static final class Accumulate implements Component {
        private long acc = 0;

        public long step(long x) {
            acc = (acc + x) % M;
            return acc;
        }
    }

    static final class Threshold implements Component {
        private final long limit;
        private final LongConsumer onFire;

        Threshold(long limit, LongConsumer onFire) { this.limit = limit; this.onFire = onFire; }

        public long step(long x) {
            if (x > limit) onFire.accept(x);
            return x;
        }
    }

    static final class Delay implements Component {
        private final long[] ring = new long[4];
        private int pos = 0;

        public long step(long x) {
            long out = ring[pos];
            ring[pos] = x;
            pos = (pos + 1) % 4;
            return out;
        }
    }

    static final class Map implements Component {
        private final LongUnaryOperator f;

        Map(LongUnaryOperator f) { this.f = f; }

        public long step(long x) { return f.applyAsLong(x); }
    }

    public static void main(String[] args) {
        Stats stats = new Stats();
        List<Component> pipeline = new ArrayList<>();
        for (int j = 0; j < K; j++) {
            long r = next();
            long kind = r % 6;
            long a = r / 6 % 1000 + 1;
            long b = r / 6000 % 1000;
            switch ((int) kind) {
                case 0 -> pipeline.add(new Counter());
                case 1 -> pipeline.add(new Scale(a));
                case 2 -> pipeline.add(new Accumulate());
                case 3 -> pipeline.add(new Threshold(a * 1000, x -> {
                    stats.fired += 1;
                    stats.firedSum = (stats.firedSum + x * a) % M;
                }));
                case 4 -> pipeline.add(new Delay());
                default -> pipeline.add(new Map(v -> (v * a + b) % M));
            }
        }
        long total = 0;
        for (int t = 0; t < T; t++) {
            long x = next() % M;
            for (Component c : pipeline) x = c.step(x);
            total = (total + x) % M;
        }
        System.out.println("total " + total + "\nfired " + stats.fired + "\nfiredsum " + stats.firedSum);
    }
}
