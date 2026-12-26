// regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
// headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
// matches counted, then the five IUB substitutions made one after another;
// prints the counts and the three lengths.  java.util.regex, on an
// ISO-8859-1 string (one char per byte).
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class Main {
    static final String[] VARIANTS = {
        "agggtaaa|tttaccct", "[cgt]gggtaaa|tttaccc[acg]", "a[act]ggtaaa|tttacc[agt]t",
        "ag[act]gtaaa|tttac[agt]ct", "agg[act]taaa|ttta[agt]cct", "aggg[acg]aaa|ttt[cgt]ccct",
        "agggt[cgt]aa|tt[acg]accct", "agggta[cgt]a|t[acg]taccct", "agggtaa[cgt]|[acg]ttaccct"};
    static final String[][] SUBST = {
        {"tHa[Nt]", "<4>"}, {"aND|caN|Ha[DS]|WaS", "<3>"}, {"a[NSt]|BY", "<2>"}, {"<[^>]*>", "|"}, {"\\|[^|][^|]*\\|", "-"}};

    public static void main(String[] args) {
        String text;
        try {
            text = new String(Files.readAllBytes(Path.of("input.txt")), StandardCharsets.ISO_8859_1);
        } catch (IOException e) {
            System.out.println("no input.txt");
            System.exit(1);
            return;
        }
        String seq = Pattern.compile(">[^\n]*\n|\n").matcher(text).replaceAll("");
        StringBuilder out = new StringBuilder();
        for (String v : VARIANTS) {
            Matcher m = Pattern.compile(v).matcher(seq);
            int c = 0;
            while (m.find()) c++;
            out.append(v).append(' ').append(c).append('\n');
        }
        String s = seq;
        for (String[] p : SUBST) s = Pattern.compile(p[0]).matcher(s).replaceAll(Matcher.quoteReplacement(p[1]));
        out.append('\n').append(text.length()).append('\n').append(seq.length()).append('\n').append(s.length());
        System.out.println(out);
    }
}
