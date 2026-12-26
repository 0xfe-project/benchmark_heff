// http_bulk: M GETs of BASE/blob/SIZE, one after another, by java.net.http's
// HttpClient (HTTP/1.1, kept alive), each body read whole (a byte[]): the
// bodies' bytes added up, and of each its first, middle and last byte.
// main BASE M SIZE
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

public class Main {
    public static void main(String[] args) throws Exception {
        if (args.length < 3) { System.out.println("main BASE M SIZE"); System.exit(1); }
        int m = Integer.parseInt(args[1]);
        URI uri = URI.create(args[0] + "/blob/" + args[2]);
        HttpClient client = HttpClient.newBuilder().version(HttpClient.Version.HTTP_1_1).build();
        long bytes = 0, sample = 0;
        for (int i = 0; i < m; i++) {
            byte[] b = client.send(HttpRequest.newBuilder(uri).build(), HttpResponse.BodyHandlers.ofByteArray()).body();
            bytes += b.length;
            if (b.length > 0) sample += (b[0] & 0xff) + (b[b.length / 2] & 0xff) + (b[b.length - 1] & 0xff);
        }
        System.out.println("requests " + m + " bytes " + bytes + " sample " + sample);
    }
}
