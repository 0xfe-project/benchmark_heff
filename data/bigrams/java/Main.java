// bigrams: the text split into lines and each line into words at ' '
// (String.split); each word and each pair of consecutive words on a line (a
// key w1 + " " + w2) counted in a HashMap<String, Integer> (merge); the
// bigram keys sorted (String order = byte order on ASCII).
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
  static final long P = 1000000007L;

  // the most frequent key, the smallest of those tied
  static Map.Entry<String, Integer> top(Map<String, Integer> m) {
    Map.Entry<String, Integer> best = null;
    for (Map.Entry<String, Integer> e : m.entrySet()) {
      if (best == null || e.getValue() > best.getValue()
          || (e.getValue().equals(best.getValue()) && e.getKey().compareTo(best.getKey()) < 0)) best = e;
    }
    return best;
  }

  public static void main(String[] args) throws Exception {
    String text = Files.readString(Path.of("input.txt"), StandardCharsets.US_ASCII);
    Map<String, Integer> counts1 = new HashMap<>();
    Map<String, Integer> counts2 = new HashMap<>();
    long words = 0, bigrams = 0;
    for (String line : text.split("\n")) {
      if (line.isEmpty()) continue;
      String[] ws = line.split(" ");
      for (int i = 0; i < ws.length; i++) {
        counts1.merge(ws[i], 1, Integer::sum);
        words++;
        if (i > 0) {
          counts2.merge(ws[i - 1] + " " + ws[i], 1, Integer::sum);
          bigrams++;
        }
      }
    }
    List<String> keys = new ArrayList<>(counts2.keySet());
    Collections.sort(keys);
    long check = 0;
    for (int r = 0; r < keys.size(); r++) check = (check + (long) (r + 1) * counts2.get(keys.get(r))) % P;
    Map.Entry<String, Integer> tw = top(counts1), tb = top(counts2);
    System.out.println("words " + words + "\nbigrams " + bigrams + "\ndistinct_words " + counts1.size()
        + "\ndistinct_bigrams " + counts2.size() + "\ntop_word " + tw.getKey() + " " + tw.getValue()
        + "\ntop_bigram " + tb.getKey() + " " + tb.getValue() + "\ncheck " + check);
  }
}
