import socket
import sys

SIZE = 64
CYCLE = 95


def main(host, port, rounds):
    pattern = bytes(32 + j % CYCLE for j in range(CYCLE + SIZE))
    messages = [pattern[start:start + SIZE] for start in range(CYCLE)]
    reply = bytearray(SIZE)
    view = memoryview(reply)
    total = checksum = 0
    with socket.create_connection((host, port)) as connection:
        connection.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        for i in range(rounds):
            connection.sendall(messages[i % CYCLE])
            have = 0
            while have < SIZE:
                n = connection.recv_into(view[have:])
                if n == 0:
                    raise EOFError("connection closed")
                have += n
            total += have
            checksum += reply[i % SIZE]
    print(f"rounds {rounds} bytes {total} sum {checksum}")


if len(sys.argv) < 4:
    sys.exit("main HOST PORT ROUNDS")
main(sys.argv[1], int(sys.argv[2]), int(sys.argv[3]))
