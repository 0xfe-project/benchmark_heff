// lines: wc and grep at once, a line at a time (a getline over a 64 KiB
// buffer of the FileInputStream, the line with its '\n'): each line's words
// (runs of bytes other than space and tab), and whether "heff" is in it.
// main FILE
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Arrays;

public class Main {
    // getline: the next line, its '\n' included, into line[0..len)
    static final class LineReader {
        final InputStream in;
        final byte[] buf = new byte[1 << 16];
        int pos = 0, lim = 0;
        byte[] line = new byte[256];
        int len = 0;

        LineReader(InputStream in) { this.in = in; }

        boolean next() throws IOException {
            len = 0;
            for (;;) {
                if (pos == lim) {
                    lim = in.read(buf, 0, buf.length);
                    pos = 0;
                    if (lim <= 0) { lim = 0; return len > 0; }
                }
                int i = pos;
                while (i < lim && buf[i] != '\n') i++;
                boolean nl = i < lim;
                int end = nl ? i + 1 : i;
                if (len + end - pos > line.length) line = Arrays.copyOf(line, Math.max(line.length * 2, len + end - pos));
                System.arraycopy(buf, pos, line, len, end - pos);
                len += end - pos;
                pos = end;
                if (nl) return true;
            }
        }
    }

    static boolean containsHeff(byte[] s, int n) {
        for (int i = 0; i + 4 <= n; i++)
            if (s[i] == 'h' && s[i + 1] == 'e' && s[i + 2] == 'f' && s[i + 3] == 'f') return true;
        return false;
    }

    public static void main(String[] args) throws IOException {
        if (args.length < 1) { System.out.println("main FILE"); System.exit(1); }
        InputStream in;
        try { in = new FileInputStream(args[0]); } catch (IOException e) { System.out.println("cannot read " + args[0]); System.exit(1); return; }
        long lines = 0, words = 0, bytes = 0, matches = 0;
        LineReader r = new LineReader(in);
        while (r.next()) {
            byte[] l = r.line;
            int n = r.len;
            bytes += n;
            if (l[n - 1] == '\n') { lines++; n--; }
            boolean inw = false;
            for (int i = 0; i < n; i++) {
                byte c = l[i];
                if (c == ' ' || c == '\t') inw = false;
                else { if (!inw) words++; inw = true; }
            }
            if (containsHeff(l, n)) matches++;
        }
        in.close();
        System.out.println("lines " + lines + " words " + words + " bytes " + bytes + " match " + matches);
    }
}
