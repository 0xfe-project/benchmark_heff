// simplify: random expression trees (constants, x, +, -, *, negation;
// drawn from MINSTD, x = x * 48271 % 2147483647 from 42), each one's
// derivative by x (raw, sharing its subtrees), then that simplified bottom
// up by rewriting (constant folding mod 1000003, x+0, x*1, x*0, --x); the
// sizes of the three and the simplified one's value at x = 3 summed over
// the trees.  Nodes a sealed interface of records, taken apart by
// pattern-matching switches.
public class Main {
    static final long M = 1000003;
    static final int TREES = 3000, DEPTH = 14;

    sealed interface E permits Const, Var, Add, Sub, Mul, Neg {}
    record Const(long c) implements E {}
    record Var() implements E {}
    record Add(E a, E b) implements E {}
    record Sub(E a, E b) implements E {}
    record Mul(E a, E b) implements E {}
    record Neg(E a) implements E {}

    static long seed = 42;
    static long next() { return seed = seed * 48271 % 2147483647; }

    static E gen(int d) {
        long x = next();
        if (d == 0 || x % 6 == 0) {
            long y = next();
            return y % 3 == 0 ? new Var() : new Const(y % 10);
        }
        long op = x % 4;
        if (op == 0) return new Neg(gen(d - 1));
        E a = gen(d - 1);
        E b = gen(d - 1);
        return op == 1 ? new Add(a, b) : op == 2 ? new Sub(a, b) : new Mul(a, b);
    }

    static E deriv(E e) {
        return switch (e) {
            case Const c -> new Const(0);
            case Var v -> new Const(1);
            case Add(E a, E b) -> new Add(deriv(a), deriv(b));
            case Sub(E a, E b) -> new Sub(deriv(a), deriv(b));
            case Mul(E a, E b) -> new Add(new Mul(deriv(a), b), new Mul(a, deriv(b)));
            case Neg(E a) -> new Neg(deriv(a));
        };
    }

    static boolean is(E e, long c) { return e instanceof Const(long x) && x == c; }

    static E add(E a, E b) {
        if (a instanceof Const(long x) && b instanceof Const(long y)) return new Const((x + y) % M);
        if (is(a, 0)) return b;
        if (is(b, 0)) return a;
        return new Add(a, b);
    }

    static E sub(E a, E b) {
        if (a instanceof Const(long x) && b instanceof Const(long y)) return new Const(Math.floorMod(x - y, M));
        if (is(b, 0)) return a;
        return new Sub(a, b);
    }

    static E mul(E a, E b) {
        if (a instanceof Const(long x) && b instanceof Const(long y)) return new Const(x * y % M);
        if (is(a, 0) || is(b, 0)) return new Const(0);
        if (is(a, 1)) return b;
        if (is(b, 1)) return a;
        return new Mul(a, b);
    }

    static E neg(E a) {
        if (a instanceof Const(long x)) return new Const((M - x) % M);
        if (a instanceof Neg(E y)) return y;
        return new Neg(a);
    }

    static E simplify(E e) {
        return switch (e) {
            case Add(E a, E b) -> add(simplify(a), simplify(b));
            case Sub(E a, E b) -> sub(simplify(a), simplify(b));
            case Mul(E a, E b) -> mul(simplify(a), simplify(b));
            case Neg(E a) -> neg(simplify(a));
            default -> e;
        };
    }

    static long size(E e) {
        return switch (e) {
            case Add(E a, E b) -> 1 + size(a) + size(b);
            case Sub(E a, E b) -> 1 + size(a) + size(b);
            case Mul(E a, E b) -> 1 + size(a) + size(b);
            case Neg(E a) -> 1 + size(a);
            default -> 1;
        };
    }

    static long value(E e) {
        return switch (e) {
            case Const(long c) -> c;
            case Var v -> 3;
            case Add(E a, E b) -> (value(a) + value(b)) % M;
            case Sub(E a, E b) -> Math.floorMod(value(a) - value(b), M);
            case Mul(E a, E b) -> value(a) * value(b) % M;
            case Neg(E a) -> (M - value(a)) % M;
        };
    }

    public static void main(String[] args) {
        long se = 0, sd = 0, ss = 0, ev = 0;
        for (int t = 0; t < TREES; t++) {
            E e = gen(DEPTH), d = deriv(e), s = simplify(d);
            se += size(e);
            sd += size(d);
            ss += size(s);
            ev = (ev + value(s)) % M;
        }
        System.out.println("trees " + TREES + " sizes " + se + " " + sd + " " + ss + " eval " + ev);
    }
}
