// json: input.json parsed into a tree of Java objects (LinkedHashMap,
// ArrayList, Long, Double, String, Boolean, null) by a hand-written
// recursive-descent parser (the JDK has no JSON), the tree walked (how
// many objects, arrays, numbers and their sum, strings and their bytes,
// booleans and nulls), then written back minified into a StringBuilder,
// whose length (UTF-8 bytes) is printed.
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class Main {
    static final class Parser {
        final String s;
        int i = 0;

        Parser(String s) { this.s = s; }

        void ws() {
            while (i < s.length()) {
                char c = s.charAt(i);
                if (c != ' ' && c != '\n' && c != '\t' && c != '\r') break;
                i++;
            }
        }

        void expect(char c) {
            if (s.charAt(i) != c) throw new IllegalStateException("expected " + c + " at " + i);
            i++;
        }

        String string() {
            int start = i;
            while (s.charAt(i) != '"' && s.charAt(i) != '\\') i++;
            if (s.charAt(i) == '"') return s.substring(start, i++);
            StringBuilder b = new StringBuilder(s.substring(start, i));
            for (;;) {
                char c = s.charAt(i++);
                if (c == '"') return b.toString();
                if (c != '\\') { b.append(c); continue; }
                char e = s.charAt(i++);
                switch (e) {
                    case 'n' -> b.append('\n');
                    case 't' -> b.append('\t');
                    case 'r' -> b.append('\r');
                    case 'b' -> b.append('\b');
                    case 'f' -> b.append('\f');
                    case 'u' -> { b.append((char) Integer.parseInt(s.substring(i, i + 4), 16)); i += 4; }
                    default -> b.append(e);
                }
            }
        }

        Object value() {
            ws();
            char c = s.charAt(i);
            switch (c) {
                case '{' -> {
                    i++;
                    Map<String, Object> m = new LinkedHashMap<>();
                    ws();
                    if (s.charAt(i) == '}') { i++; return m; }
                    for (;;) {
                        ws();
                        expect('"');
                        String k = string();
                        ws();
                        expect(':');
                        m.put(k, value());
                        ws();
                        char d = s.charAt(i++);
                        if (d == '}') return m;
                        if (d != ',') throw new IllegalStateException("object");
                    }
                }
                case '[' -> {
                    i++;
                    List<Object> a = new ArrayList<>();
                    ws();
                    if (s.charAt(i) == ']') { i++; return a; }
                    for (;;) {
                        a.add(value());
                        ws();
                        char d = s.charAt(i++);
                        if (d == ']') return a;
                        if (d != ',') throw new IllegalStateException("array");
                    }
                }
                case '"' -> { i++; return string(); }
                case 't' -> { i += 4; return Boolean.TRUE; }
                case 'f' -> { i += 5; return Boolean.FALSE; }
                case 'n' -> { i += 4; return null; }
                default -> {
                    int start = i;
                    if (s.charAt(i) == '-') i++;
                    while (i < s.length() && Character.isDigit(s.charAt(i))) i++;
                    if (i < s.length() && (s.charAt(i) == '.' || s.charAt(i) == 'e' || s.charAt(i) == 'E')) {
                        while (i < s.length() && "0123456789.eE+-".indexOf(s.charAt(i)) >= 0) i++;
                        return Double.parseDouble(s.substring(start, i));
                    }
                    return Long.parseLong(s, start, i, 10);
                }
            }
        }
    }

    static long objects, arrays, numbers, sum, strings, bytes, bools, nulls;

    static void walk(Object v) {
        switch (v) {
            case null -> nulls++;
            case Boolean b -> bools++;
            case Long n -> { numbers++; sum += n; }
            case Double d -> { numbers++; sum += (long) (double) d; }
            case String s -> { strings++; bytes += s.getBytes(StandardCharsets.UTF_8).length; }
            case List<?> a -> { arrays++; for (Object x : a) walk(x); }
            case Map<?, ?> m -> { objects++; for (Object x : m.values()) walk(x); }
            default -> throw new IllegalStateException();
        }
    }

    static void quoted(StringBuilder o, String s) {
        o.append('"');
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"' -> o.append("\\\"");
                case '\\' -> o.append("\\\\");
                case '\n' -> o.append("\\n");
                case '\t' -> o.append("\\t");
                case '\r' -> o.append("\\r");
                default -> {
                    if (c < 0x20) o.append(String.format("\\u%04x", (int) c));
                    else o.append(c);
                }
            }
        }
        o.append('"');
    }

    static void emit(StringBuilder o, Object v) {
        switch (v) {
            case null -> o.append("null");
            case Boolean b -> o.append(b ? "true" : "false");
            case Long n -> o.append(n.longValue());
            case Double d -> o.append(d.doubleValue());
            case String s -> quoted(o, s);
            case List<?> a -> {
                o.append('[');
                boolean first = true;
                for (Object x : a) { if (!first) o.append(','); first = false; emit(o, x); }
                o.append(']');
            }
            case Map<?, ?> m -> {
                o.append('{');
                boolean first = true;
                for (Map.Entry<?, ?> e : m.entrySet()) {
                    if (!first) o.append(',');
                    first = false;
                    quoted(o, (String) e.getKey());
                    o.append(':');
                    emit(o, e.getValue());
                }
                o.append('}');
            }
            default -> throw new IllegalStateException();
        }
    }

    public static void main(String[] args) {
        String text;
        try {
            text = Files.readString(Path.of("input.json"));
        } catch (IOException e) {
            System.out.println("no input.json");
            System.exit(1);
            return;
        }
        Object root = new Parser(text).value();
        walk(root);
        StringBuilder o = new StringBuilder();
        emit(o, root);
        System.out.println("objects " + objects + " arrays " + arrays + " numbers " + numbers + " sum " + sum + " strings " + strings
            + " bytes " + bytes + " bools " + bools + " nulls " + nulls + "\nlength " + o.toString().getBytes(StandardCharsets.UTF_8).length);
    }
}
