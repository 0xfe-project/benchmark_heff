// str_concat: a StringBuilder for s; fields as substrings; t by String.join
// of the reversed fields.
import java.util.ArrayList;
import java.util.Collections;

public class Main {
    static final long N = 10_000_000L;

    public static void main(String[] args) {
        StringBuilder b = new StringBuilder();
        for (long i = 0; i < N; i++) b.append((i * 7919) % 1000003).append(',');
        String s = b.toString();
        ArrayList<String> fields = new ArrayList<>();
        long h = 0;
        int start = 0;
        for (int i = 0; i < s.length(); i++) {
            if (s.charAt(i) == ',') {
                String f = s.substring(start, i);
                h = (h * 31 + f.length() + f.charAt(0)) % 1000000007;
                fields.add(f);
                start = i + 1;
            }
        }
        Collections.reverse(fields);
        String t = String.join(";", fields);
        long sample = 0;
        for (int i = 0; i < t.length(); i += 1000) sample += t.charAt(i);
        System.out.println("len_s " + s.length() + "\nfields " + fields.size() + "\nhash " + h + "\nlen_t " + t.length() + "\nsample " + sample);
    }
}
