// csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
// may be quoted, "" a quote inside) parsed by a hand-written RFC 4180
// state machine over the text (the JDK has no CSV), and per city (a
// TreeMap, byte order for this ASCII): rows, the sum of the amounts (in
// cents), the sum of the quantities and the largest amount.
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Map;
import java.util.TreeMap;

public class Main {
    static final class City { long rows, cents, qty, max; }

    static long number(String s) {
        long v = 0;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c != '.') v = v * 10 + (c - '0');
        }
        return v;
    }

    public static void main(String[] args) {
        String s;
        try {
            s = new String(Files.readAllBytes(Path.of("input.csv")), StandardCharsets.ISO_8859_1);
        } catch (IOException e) {
            System.out.println("no input.csv");
            System.exit(1);
            return;
        }
        int n = s.length(), i = s.indexOf('\n') + 1;
        TreeMap<String, City> cities = new TreeMap<>();
        long rows = 0;
        ArrayList<String> field = new ArrayList<>();
        StringBuilder b = new StringBuilder();
        while (i < n) {
            field.clear();
            for (;;) {
                if (s.charAt(i) == '"') {
                    b.setLength(0);
                    i++;
                    for (;;) {
                        char c = s.charAt(i);
                        if (c == '"') {
                            if (i + 1 < n && s.charAt(i + 1) == '"') { b.append('"'); i += 2; continue; }
                            i++;
                            break;
                        }
                        b.append(c);
                        i++;
                    }
                    field.add(b.toString());
                } else {
                    int st = i;
                    while (i < n && s.charAt(i) != ',' && s.charAt(i) != '\n') i++;
                    field.add(s.substring(st, i));
                }
                if (i >= n || s.charAt(i) == '\n') { i++; break; }
                i++;
            }
            rows++;
            long cents = number(field.get(3)), qty = number(field.get(4));
            City c = cities.computeIfAbsent(field.get(2), k -> new City());
            c.rows++;
            c.cents += cents;
            c.qty += qty;
            c.max = Math.max(c.max, cents);
        }
        StringBuilder out = new StringBuilder("rows " + rows + "\n");
        for (Map.Entry<String, City> e : cities.entrySet()) {
            City c = e.getValue();
            out.append(e.getKey()).append(' ').append(c.rows).append(' ').append(c.cents).append(' ').append(c.qty).append(' ').append(c.max).append('\n');
        }
        System.out.print(out);
    }
}
