// str_words: words split at ' ' and '\n' by a scan of the bytes, counted in
// a HashMap keyed by each word's bytes as an ISO-8859-1 String (one char per
// byte, so String order is the byte order), then sorted.
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;

public class Main {
    public static void main(String[] args) {
        byte[] s;
        try {
            s = Files.readAllBytes(Path.of("input.txt"));
        } catch (IOException e) {
            System.out.println("no input.txt");
            System.exit(1);
            return;
        }
        HashMap<String, Long> counts = new HashMap<>();
        long words = 0;
        int start = 0;
        for (int i = 0; i <= s.length; i++) {
            if (i == s.length || s[i] == ' ' || s[i] == '\n') {
                if (start < i) {
                    counts.merge(new String(s, start, i - start, StandardCharsets.ISO_8859_1), 1L, Long::sum);
                    words++;
                }
                start = i + 1;
            }
        }
        ArrayList<String> keys = new ArrayList<>(counts.keySet());
        Collections.sort(keys);
        long best = 0, sum = 0;
        for (int j = 0; j < keys.size(); j++) {
            long c = counts.get(keys.get(j));
            if (c > best) best = c;
            sum = (sum + (long) (j + 1) * c) % 1000000007;
        }
        System.out.println("words " + words + "\ndistinct " + keys.size() + "\nmax " + best + "\ncheck " + sum);
    }
}
