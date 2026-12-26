// smallfiles: N small files made in DIR (file i: "file i\n", i % 50 + 1
// times), the directory listed (sorted), each read back, each removed, and
// DIR removed (java.nio.file.Files).  main DIR N
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public class Main {
    public static void main(String[] args) throws IOException {
        if (args.length < 2) { System.out.println("main DIR N"); System.exit(1); }
        Path dir = Path.of(args[0]);
        int n = Integer.parseInt(args[1]);
        Files.createDirectories(dir);
        int written = 0;
        for (int i = 0; i < n; i++) {
            try {
                Files.write(dir.resolve("f" + i + ".txt"), ("file " + i + "\n").repeat(i % 50 + 1).getBytes(StandardCharsets.US_ASCII));
                written++;
            } catch (IOException e) {}
        }
        String[] names;
        try (var s = Files.list(dir)) {
            names = s.map(p -> p.getFileName().toString()).sorted().toArray(String[]::new);
        }
        long bytes = 0;
        for (String name : names) {
            try { bytes += Files.readAllBytes(dir.resolve(name)).length; } catch (IOException e) {}
        }
        int removed = 0;
        for (String name : names) {
            try { Files.delete(dir.resolve(name)); removed++; } catch (IOException e) {}
        }
        Files.delete(dir);
        System.out.println("files " + written + " listed " + names.length + " bytes " + bytes + " removed " + removed);
    }
}
