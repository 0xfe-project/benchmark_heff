// pidigits: the benchmarks game's pidigits, N = 5000 digits of pi by the
// unbounded spigot (Gibbons) on BigIntegers; ten digits a line, then a
// tab, ':' and how many so far.
import java.math.BigInteger;

public class Main {
    static final int N = 5000;

    public static void main(String[] args) {
        BigInteger acc = BigInteger.ZERO, den = BigInteger.ONE, num = BigInteger.ONE;
        StringBuilder out = new StringBuilder(), line = new StringBuilder();
        long k = 0;
        int i = 0;
        while (i < N) {
            k++;
            BigInteger k2 = BigInteger.valueOf(k * 2 + 1);
            acc = acc.add(num.shiftLeft(1)).multiply(k2);
            den = den.multiply(k2);
            num = num.multiply(BigInteger.valueOf(k));
            if (num.compareTo(acc) > 0) continue;
            BigInteger[] qr = num.multiply(BigInteger.valueOf(3)).add(acc).divideAndRemainder(den);
            if (qr[1].add(num).compareTo(den) >= 0) continue;
            line.append(qr[0].intValue());
            i++;
            if (i % 10 == 0 || i == N) {
                while (line.length() < 10) line.append(' ');
                out.append(line).append("\t:").append(i).append('\n');
                line.setLength(0);
            }
            acc = acc.subtract(den.multiply(qr[0])).multiply(BigInteger.TEN);
            num = num.multiply(BigInteger.TEN);
        }
        System.out.print(out);
    }
}
