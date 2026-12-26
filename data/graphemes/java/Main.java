// graphemes: input.txt split into lines and words (' '), each word into
// grapheme clusters by java.text.BreakIterator.getCharacterInstance()
// (UAX #29 extended grapheme clusters since JDK 20); clusters counted in a
// HashMap<String, Integer>; each word reversed by clusters into a
// StringBuilder, the reversed text hashed code point by code point:
// h = (h * 31 + cp) mod 1000000007.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.text.BreakIterator;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;

public class Main {
    public static void main(String[] args) throws IOException {
        final long P = 1000000007L;
        String text = Files.readString(Path.of("input.txt"));
        BreakIterator bi = BreakIterator.getCharacterInstance();
        HashMap<String, Integer> counts = new HashMap<>();
        StringBuilder reversed = new StringBuilder(text.length());
        long lines = 0, words = 0, graphemes = 0, scalars = 0;
        List<String> g = new ArrayList<>();
        for (String line : text.split("\n")) {
            lines++;
            boolean first = true;
            for (String word : line.split(" ")) {
                words++;
                scalars += word.codePointCount(0, word.length());
                g.clear();
                bi.setText(word);
                for (int start = bi.first(), end = bi.next(); end != BreakIterator.DONE; start = end, end = bi.next()) {
                    String c = word.substring(start, end);
                    g.add(c);
                    counts.merge(c, 1, Integer::sum);
                }
                graphemes += g.size();
                if (!first) reversed.append(' ');
                first = false;
                Collections.reverse(g);
                for (String c : g) reversed.append(c);
            }
            reversed.append('\n');
        }
        long h = 0;
        for (int i = 0; i < reversed.length(); ) {
            int cp = reversed.codePointAt(i);
            h = (h * 31 + cp) % P;
            i += Character.charCount(cp);
        }
        System.out.println("lines " + lines);
        System.out.println("words " + words);
        System.out.println("graphemes " + graphemes);
        System.out.println("scalars " + scalars);
        System.out.println("distinct " + counts.size());
        System.out.println("maxcount " + Collections.max(counts.values()));
        System.out.println("hash " + h);
    }
}
