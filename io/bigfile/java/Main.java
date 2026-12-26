// bigfile: read IN whole, sum its bytes and count newlines, write it to
// OUT, read OUT back and compare, remove OUT.  main IN OUT
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;

public class Main {
    public static void main(String[] args) throws IOException {
        if (args.length < 2) { System.out.println("main IN OUT"); System.exit(1); }
        Path src = Path.of(args[0]), dst = Path.of(args[1]);
        byte[] s;
        try { s = Files.readAllBytes(src); } catch (IOException e) { System.out.println("cannot read " + src); System.exit(1); return; }
        long sum = 0, nl = 0;
        for (byte b : s) {
            sum += b & 0xff;
            if (b == '\n') nl++;
        }
        try { Files.write(dst, s); } catch (IOException e) { System.out.println("cannot write " + dst); System.exit(1); return; }
        byte[] back = null;
        try { back = Files.readAllBytes(dst); } catch (IOException e) {}
        Files.delete(dst);
        String copy = back == null ? "unread" : Arrays.equals(back, s) ? "ok" : "differs";
        System.out.println("bytes " + s.length + " lines " + nl + " sum " + sum + " copy " + copy);
    }
}
