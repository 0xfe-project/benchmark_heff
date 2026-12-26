// knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
// the >THREE sequence (upper-cased) and its k-mers counted in a
// HashMap<String, Integer> (each a substring) for k = 1, 2, 3, 4, 6, 12,
// 18; prints the 1-mers and 2-mers by count (then by name) and the counts
// of five sequences.  (Counts, not the game's percentages: no float to
// round.)
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;

public class Main {
    static HashMap<String, Integer> count(String seq, int k) {
        HashMap<String, Integer> m = new HashMap<>();
        for (int i = 0; i + k <= seq.length(); i++) m.merge(seq.substring(i, i + k), 1, Integer::sum);
        return m;
    }

    public static void main(String[] args) {
        String text;
        try {
            text = new String(Files.readAllBytes(Path.of("input.txt")), StandardCharsets.ISO_8859_1);
        } catch (IOException e) {
            System.out.println("no input.txt");
            System.exit(1);
            return;
        }
        int start = text.indexOf('\n', text.indexOf(">THREE")) + 1;
        int end = text.indexOf('>', start);
        String seq = text.substring(start, end < 0 ? text.length() : end).replace("\n", "").toUpperCase();
        StringBuilder out = new StringBuilder();
        for (int k = 1; k <= 2; k++) {
            ArrayList<Map.Entry<String, Integer>> all = new ArrayList<>(count(seq, k).entrySet());
            all.sort((a, b) -> !a.getValue().equals(b.getValue()) ? b.getValue() - a.getValue() : a.getKey().compareTo(b.getKey()));
            for (Map.Entry<String, Integer> e : all) out.append(e.getKey()).append(' ').append(e.getValue()).append('\n');
            out.append('\n');
        }
        for (String s : new String[] {"GGT", "GGTA", "GGTATT", "GGTATTTTAATT", "GGTATTTTAATTTATAGT"})
            out.append(count(seq, s.length()).getOrDefault(s, 0)).append('\t').append(s).append('\n');
        System.out.print(out);
    }
}
