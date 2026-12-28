import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;

public class Main {
    static final String GREETING = "Hello, World!";
    static long plaintext;
    static long json;
    static long bytes;

    static void answer(HttpExchange exchange, String type, String text) throws IOException {
        byte[] body = text.getBytes(StandardCharsets.UTF_8);
        bytes += body.length;
        exchange.getResponseHeaders().set("Content-Type", type);
        exchange.sendResponseHeaders(200, body.length);
        try (var out = exchange.getResponseBody()) {
            out.write(body);
        }
    }

    public static void main(String[] args) throws IOException {
        if (args.length < 1) {
            System.out.println("main PORT");
            System.exit(1);
        }
        var address = new InetSocketAddress(InetAddress.getLoopbackAddress(), Integer.parseInt(args[0]));
        HttpServer server = HttpServer.create(address, 128);
        server.createContext("/plaintext", exchange -> {
            plaintext++;
            answer(exchange, "text/plain", GREETING);
        });
        server.createContext("/json/", exchange -> {
            json++;
            int id = Integer.parseInt(exchange.getRequestURI().getPath().substring(6));
            answer(exchange, "application/json", "{\"id\":" + id + ",\"message\":\"" + GREETING + "\"}");
        });
        server.createContext("/quit", exchange -> {
            System.out.printf("plaintext %d json %d bytes %d%n", plaintext, json, bytes);
            System.exit(0);
        });
        server.start();
    }
}
