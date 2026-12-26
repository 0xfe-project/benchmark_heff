// parsing_dollars: a parser of lines of '$'s reading characters made on
// demand by a feeder object (its i, j: for i in 1..N, a '\n' then i
// '$'s, then one more '\n'); each line's count emitted to a summer
// object; read gives -1 for stop, which leaves the parse loop.
public class Main {
    static final long N = 30000;

    static final class Feeder {
        final long n;
        long i = 0, j = 0;
        Feeder(long n) { this.n = n; }
        int read() {
            if (i > n) return -1; // stop
            if (j == 0) { i++; j = i; return '\n'; }
            j--;
            return '$';
        }
    }

    static final class Summer {
        long sum = 0;
        void emit(long a) { sum += a; }
    }

    static void parse(Feeder f, Summer s) {
        long a = 0;
        for (;;) {
            int c = f.read();
            if (c == '$') a++;
            else if (c == '\n') { s.emit(a); a = 0; }
            else return;
        }
    }

    public static void main(String[] args) {
        Summer s = new Summer();
        parse(new Feeder(N), s);
        System.out.println(s.sum);
    }
}
