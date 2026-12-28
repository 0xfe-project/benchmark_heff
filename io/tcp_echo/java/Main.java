import java.io.EOFException;
import java.io.IOException;
import java.net.Socket;

public class Main {
    static final int SIZE = 64;
    static final int CYCLE = 95;

    public static void main(String[] args) throws IOException {
        if (args.length < 3) {
            System.out.println("main HOST PORT ROUNDS");
            System.exit(1);
        }
        int rounds = Integer.parseInt(args[2]);
        byte[] pattern = new byte[CYCLE + SIZE];
        for (int j = 0; j < pattern.length; j++) pattern[j] = (byte) (32 + j % CYCLE);
        byte[] reply = new byte[SIZE];
        long bytes = 0;
        long sum = 0;
        try (Socket socket = new Socket(args[0], Integer.parseInt(args[1]))) {
            socket.setTcpNoDelay(true);
            var in = socket.getInputStream();
            var out = socket.getOutputStream();
            for (int i = 0; i < rounds; i++) {
                out.write(pattern, i % CYCLE, SIZE);
                int have = in.readNBytes(reply, 0, SIZE);
                if (have < SIZE) throw new EOFException();
                bytes += have;
                sum += reply[i % SIZE];
            }
        }
        System.out.printf("rounds %d bytes %d sum %d%n", rounds, bytes, sum);
    }
}
