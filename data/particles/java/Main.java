// particles: an array of objects, updated in place.
public class Main {
    static final int COUNT = 1000;
    static final int STEPS = 400_000;

    static final class P {
        long x, y, vx, vy, hits;

        P(long x, long y, long vx, long vy) {
            this.x = x; this.y = y; this.vx = vx; this.vy = vy;
        }
    }

    public static void main(String[] args) {
        P[] ps = new P[COUNT];
        for (long k = 0; k < COUNT; k++)
            ps[(int) k] = new P(k * 7919 % 100000, k * 104729 % 100000, k % 201 - 100, k % 151 - 75);
        for (int t = 0; t < STEPS; t++)
            for (P p : ps) {
                p.vy -= 1;
                p.x += p.vx;
                p.y += p.vy;
                if (p.x < 0) { p.x = -p.x; p.vx = -p.vx; p.hits++; }
                else if (p.x >= 100000) { p.x = 199998 - p.x; p.vx = -p.vx; p.hits++; }
                if (p.y < 0) { p.y = -p.y; p.vy = (-p.vy) * 9 / 10; p.hits++; }
            }
        long s = 0;
        for (P p : ps) s += p.x + 3 * p.y + 7 * p.hits + Math.abs(p.vx) + Math.abs(p.vy);
        System.out.println("check " + s);
    }
}
