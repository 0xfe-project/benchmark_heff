// str_runes: the input decoded once (new String(bytes, UTF_8)), then its
// code points iterated (codePointAt, a surrogate pair counted once),
// PASSES times.
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public class Main {
    static final int PASSES = 8;

    public static void main(String[] args) {
        String s;
        try {
            s = new String(Files.readAllBytes(Path.of("input.txt")), StandardCharsets.UTF_8);
        } catch (IOException e) {
            System.out.println("no input.txt");
            System.exit(1);
            return;
        }
        long n = 0, k = 0, sum = 0;
        for (int p = 0; p < PASSES; p++) {
            for (int i = 0; i < s.length(); ) {
                int c = s.codePointAt(i);
                i += Character.charCount(c);
                n++;
                if (c >= 128) { k++; sum += c; }
            }
        }
        System.out.println("runes " + n + "\nnonascii " + k + "\ncpsum " + sum);
    }
}
