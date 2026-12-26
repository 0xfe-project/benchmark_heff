// queens: the N queens' solutions counted by backtracking; the queens placed
// so far are a cons list of Cell records, the latest first, each column of
// a row checked against all of them.
public class Main {
    static final long N = 13;

    record Cell(long head, Cell tail) {}

    static boolean safe(long c, long d, Cell qs) {
        for (; qs != null; qs = qs.tail(), d++) {
            long q = qs.head();
            if (!(c != q && c - q != d && q - c != d)) return false;
        }
        return true;
    }

    static long place(long size, long row, Cell qs) {
        if (row == size) return 1;
        long acc = 0;
        for (long c = 0; c <= size - 1; c++)
            if (safe(c, 1, qs)) acc += place(size, row + 1, new Cell(c, qs));
        return acc;
    }

    public static void main(String[] args) {
        System.out.println(place(N, 0, null));
    }
}
