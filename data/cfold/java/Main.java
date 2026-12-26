// cfold: the Perceus paper's cfold benchmark.  An expression tree made by
// mk(D, 1) (mk(0, v) is Var 1 if v == 0 else Val v; else
// Add(mk(n-1, v+1), mk(n-1, max(v-1, 0)))), evaluated (Var as 0); then
// reassociated (the sums and products made right-leaning chains), constant
// folded bottom up, and evaluated again.  Prints both values.  The chains
// are 2^D long and every pass recurses down them, so the work runs in a
// thread with a large stack.  A sealed interface of immutable records,
// matched by switch patterns; a new node built wherever the algorithm
// builds one.

public class Main {
  static final int D = 21;

  sealed interface Expr permits Var, Val, Add, Mul {}
  record Var(long name) implements Expr {}
  record Val(long v) implements Expr {}
  record Add(Expr l, Expr r) implements Expr {}
  record Mul(Expr l, Expr r) implements Expr {}

  static Expr mk(int n, long v) {
    if (n == 0) return v == 0 ? new Var(1) : new Val(v);
    Expr l = mk(n - 1, v + 1);
    return new Add(l, mk(n - 1, Math.max(v - 1, 0)));
  }

  static Expr appendAdd(Expr e0, Expr e3) {
    if (e0 instanceof Add(Expr e1, Expr e2)) return new Add(e1, appendAdd(e2, e3));
    return new Add(e0, e3);
  }

  static Expr appendMul(Expr e0, Expr e3) {
    if (e0 instanceof Mul(Expr e1, Expr e2)) return new Mul(e1, appendMul(e2, e3));
    return new Mul(e0, e3);
  }

  static Expr reassoc(Expr e) {
    return switch (e) {
      case Add(Expr e1, Expr e2) -> { Expr a = reassoc(e1); yield appendAdd(a, reassoc(e2)); }
      case Mul(Expr e1, Expr e2) -> { Expr a = reassoc(e1); yield appendMul(a, reassoc(e2)); }
      default -> e;
    };
  }

  static Expr cfold(Expr e) {
    return switch (e) {
      case Add(Expr e1, Expr e2) -> {
        Expr a = cfold(e1), b = cfold(e2);
        if (a instanceof Val(long x)) {
          if (b instanceof Val(long y)) yield new Val(x + y);
          if (b instanceof Add(Expr f, Val(long y))) yield new Add(new Val(x + y), f);
          if (b instanceof Add(Val(long y), Expr f)) yield new Add(new Val(x + y), f);
        }
        yield new Add(a, b);
      }
      case Mul(Expr e1, Expr e2) -> {
        Expr a = cfold(e1), b = cfold(e2);
        if (a instanceof Val(long x)) {
          if (b instanceof Val(long y)) yield new Val(x * y);
          if (b instanceof Mul(Expr f, Val(long y))) yield new Mul(new Val(x * y), f);
          if (b instanceof Mul(Val(long y), Expr f)) yield new Mul(new Val(x * y), f);
        }
        yield new Mul(a, b);
      }
      default -> e;
    };
  }

  static long eval(Expr e) {
    return switch (e) {
      case Var x -> 0;
      case Val(long v) -> v;
      case Add(Expr a, Expr b) -> eval(a) + eval(b);
      case Mul(Expr a, Expr b) -> eval(a) * eval(b);
    };
  }

  public static void main(String[] args) throws InterruptedException {
    Thread t = new Thread(null, () -> {
      Expr e = mk(D, 1);
      System.out.println(eval(e));
      System.out.println(eval(cfold(reassoc(e))));
    }, "cfold", 4L << 30);
    t.start();
    t.join();
  }
}
