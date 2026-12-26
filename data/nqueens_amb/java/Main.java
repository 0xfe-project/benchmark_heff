// nqueens_amb: the N queens' solutions counted, the direct version of the
// amb (pick/fail) program: for each column, each row 1..N in order is
// picked and checked against the queens placed so far (an immutable cons
// list, the latest first); a solution counts 1, a failed check 0.
public class Main {
  static final int N = 13;

  record Cell(long head, Cell tail) {}

  static boolean safe(long queen, long diag, Cell xs) {
    for (; xs != null; xs = xs.tail(), diag++) {
      long q = xs.head();
      if (!(queen != q && queen != q + diag && queen != q - diag)) return false;
    }
    return true;
  }

  static long place(long size, long column, Cell rest) {
    if (column == 0) return 1;
    long acc = 0;
    for (long i = 1; i <= size; i++)
      if (safe(i, 1, rest)) acc += place(size, column - 1, new Cell(i, rest));
    return acc;
  }

  public static void main(String[] args) {
    System.out.println(place(N, N, null));
  }
}
