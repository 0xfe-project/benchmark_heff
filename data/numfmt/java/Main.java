// numfmt: 1M integers and 1M floats formatted into one StringBuilder, each
// on a line (append(long), String.format("%.6f")): the integers
// x - 1073741823, the floats ((x % 2000001) - 1000000) / 64 with six
// decimals (each exact in binary and in six decimals, so no rounding is
// asked of any formatter), x drawn from MINSTD (x = x * 48271 %
// 2147483647, from 42), an integer and then a float each step; prints the
// text's length and byte sum.
import java.util.Locale;

public class Main {
    static final int N = 1000000;

    public static void main(String[] args) {
        StringBuilder out = new StringBuilder(1 << 20);
        long x = 42;
        for (int i = 0; i < N; i++) {
            x = x * 48271 % 2147483647;
            out.append(x - 1073741823).append('\n');
            x = x * 48271 % 2147483647;
            out.append(String.format(Locale.ROOT, "%.6f", (double) (x % 2000001 - 1000000) / 64.0)).append('\n');
        }
        long sum = 0;
        for (int i = 0; i < out.length(); i++) sum += out.charAt(i);
        System.out.println("numbers " + 2 * N + " bytes " + out.length() + " sum " + sum);
    }
}
