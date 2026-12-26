// pipe: stdin to stdout, a line at a time (a getline over a 64 KiB buffer
// of System.in; a 64 KiB BufferedOutputStream on stdout): each line as
// "N\tLINE\n", N its number from 1, LINE with a-z made A-Z.
import java.io.BufferedOutputStream;
import java.io.FileOutputStream;
import java.io.FileDescriptor;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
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

    public static void main(String[] args) throws IOException {
        LineReader r = new LineReader(System.in);
        BufferedOutputStream out = new BufferedOutputStream(new FileOutputStream(FileDescriptor.out), 1 << 16);
        long no = 0;
        while (r.next()) {
            byte[] l = r.line;
            int n = r.len;
            if (l[n - 1] == '\n') n--;
            for (int i = 0; i < n; i++) if (l[i] >= 'a' && l[i] <= 'z') l[i] -= 32;
            out.write(Long.toString(++no).getBytes(StandardCharsets.US_ASCII));
            out.write('\t');
            out.write(l, 0, n);
            out.write('\n');
        }
        out.flush();
    }
}
