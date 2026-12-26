// base64_sha256: input.bin (32 MiB) encoded to Base64 (java.util.Base64,
// standard, padded) and decoded back, the round trip compared, and the
// SHA-256 (MessageDigest) of the bytes and of their Base64.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.Arrays;
import java.util.Base64;
import java.util.HexFormat;

public class Main {
    static String sha256(byte[] b) throws NoSuchAlgorithmException {
        return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(b));
    }

    public static void main(String[] args) throws NoSuchAlgorithmException {
        byte[] s;
        try {
            s = Files.readAllBytes(Path.of("input.bin"));
        } catch (IOException e) {
            System.out.println("no input.bin");
            System.exit(1);
            return;
        }
        byte[] e = Base64.getEncoder().encode(s);
        byte[] d = Base64.getDecoder().decode(e);
        System.out.println("encoded " + e.length + "\nroundtrip " + (Arrays.equals(d, s) ? "ok" : "differs") + "\nsha256 " + sha256(s) + "\nsha256 of base64 " + sha256(e));
    }
}
