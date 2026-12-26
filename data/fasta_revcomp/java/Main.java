// fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
// ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
// against cumulative probabilities, lines of 60, into a
// ByteArrayOutputStream), then its reverse-complement (each record's
// sequence reversed and complemented, lines of 60); prints each text's
// length and Adler-32 (java.util.zip.Adler32).
import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.util.zip.Adler32;

public class Main {
    static final int N = 1000000;
    static final String ALU = "GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA";
    static final String IUB_C = "acgtBDHKMNRSVWY";
    static final double[] IUB_P = {0.27, 0.12, 0.12, 0.27, 0.02, 0.02, 0.02, 0.02, 0.02, 0.02, 0.02, 0.02, 0.02, 0.02, 0.02};
    static final String HOMO_C = "acgt";
    static final double[] HOMO_P = {0.3029549426680, 0.1979883004921, 0.1975473066391, 0.3015094502008};

    static int last = 42;

    static double random() {
        last = (last * 3877 + 29573) % 139968;
        return last / 139968.0;
    }

    static void header(ByteArrayOutputStream o, String h) { o.writeBytes(h.getBytes(StandardCharsets.US_ASCII)); }

    static void repeat(ByteArrayOutputStream o, String h, String src, int count) {
        header(o, h);
        byte[] line = new byte[61];
        for (int i = 0; i < count;) {
            int k = 0;
            for (; k < 60 && i < count; k++, i++) line[k] = (byte) src.charAt(i % src.length());
            line[k++] = '\n';
            o.write(line, 0, k);
        }
    }

    static void randomly(ByteArrayOutputStream o, String h, String cs, double[] ps, int count) {
        header(o, h);
        double[] cum = new double[ps.length];
        double p = 0.0;
        for (int i = 0; i < ps.length; i++) { p += ps[i]; cum[i] = p; }
        byte[] line = new byte[61];
        for (int i = 0; i < count;) {
            int k = 0;
            for (; k < 60 && i < count; k++, i++) {
                double r = random();
                int j = 0;
                while (j < cum.length - 1 && !(r < cum[j])) j++;
                line[k] = (byte) cs.charAt(j);
            }
            line[k++] = '\n';
            o.write(line, 0, k);
        }
    }

    static byte[] revcomp(byte[] s) {
        byte[] comp = new byte[256];
        for (int c = 0; c < 256; c++) comp[c] = (byte) c;
        String from = "ACBDGHKMNSRUTWVYacbdghkmnsrutwvy", to = "TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR";
        for (int i = 0; i < from.length(); i++) comp[from.charAt(i)] = (byte) to.charAt(i);
        ByteArrayOutputStream o = new ByteArrayOutputStream(s.length);
        byte[] seq = new byte[s.length];
        byte[] line = new byte[61];
        int i = 0;
        while (i < s.length) {
            int e = i;
            while (s[e] != '\n') e++;
            o.write(s, i, e - i + 1);
            i = e + 1;
            int n = 0;
            while (i < s.length && s[i] != '>') {
                e = i;
                while (s[e] != '\n') e++;
                System.arraycopy(s, i, seq, n, e - i);
                n += e - i;
                i = e + 1;
            }
            for (int k = n; k > 0;) {
                int m = 0;
                for (; m < 60 && k > 0; m++) line[m] = comp[seq[--k] & 0xff];
                line[m++] = '\n';
                o.write(line, 0, m);
            }
        }
        return o.toByteArray();
    }

    static long adler(byte[] b) {
        Adler32 a = new Adler32();
        a.update(b);
        return a.getValue();
    }

    public static void main(String[] args) {
        ByteArrayOutputStream f = new ByteArrayOutputStream(1 << 20);
        repeat(f, ">ONE Homo sapiens alu\n", ALU, 2 * N);
        randomly(f, ">TWO IUB ambiguity codes\n", IUB_C, IUB_P, 3 * N);
        randomly(f, ">THREE Homo sapiens frequency\n", HOMO_C, HOMO_P, 5 * N);
        byte[] fb = f.toByteArray();
        byte[] r = revcomp(fb);
        System.out.println("fasta " + fb.length + " " + adler(fb) + "\nrevcomp " + r.length + " " + adler(r));
    }
}
