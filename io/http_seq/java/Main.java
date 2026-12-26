// http_seq: N GETs of BASE/item/I, one after another, by java.net.http's
// HttpClient (HTTP/1.1, its connection kept alive): the bodies' bytes added
// up.  main BASE N
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

public class Main {
    public static void main(String[] args) throws Exception {
        if (args.length < 2) { System.out.println("main BASE N"); System.exit(1); }
        String base = args[0];
        int n = Integer.parseInt(args[1]);
        HttpClient client = HttpClient.newBuilder().version(HttpClient.Version.HTTP_1_1).build();
        long bytes = 0;
        for (int i = 0; i < n; i++) {
            HttpRequest req = HttpRequest.newBuilder(URI.create(base + "/item/" + i)).build();
            bytes += client.send(req, HttpResponse.BodyHandlers.ofByteArray()).body().length;
        }
        System.out.println("requests " + n + " bytes " + bytes);
    }
}
