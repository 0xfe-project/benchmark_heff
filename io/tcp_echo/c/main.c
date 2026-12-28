#include <arpa/inet.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/socket.h>
#include <unistd.h>

enum { SIZE = 64, CYCLE = 95 };

static void check(int ok, const char *what) {
    if (!ok) {
        perror(what);
        exit(1);
    }
}

int main(int argc, char **argv) {
    if (argc < 4) {
        puts("main HOST PORT ROUNDS");
        return 1;
    }
    int rounds = atoi(argv[3]);
    char pattern[CYCLE + SIZE], reply[SIZE];
    for (int j = 0; j < CYCLE + SIZE; j++) pattern[j] = (char)(32 + j % CYCLE);

    int fd = socket(AF_INET, SOCK_STREAM, 0), on = 1;
    check(fd >= 0, "socket");
    setsockopt(fd, IPPROTO_TCP, TCP_NODELAY, &on, sizeof on);
    struct sockaddr_in address = {.sin_family = AF_INET, .sin_port = htons((uint16_t)atoi(argv[2]))};
    inet_pton(AF_INET, argv[1], &address.sin_addr);
    check(connect(fd, (struct sockaddr *)&address, sizeof address) == 0, "connect");

    long bytes = 0, sum = 0;
    for (int i = 0; i < rounds; i++) {
        check(write(fd, pattern + i % CYCLE, SIZE) == SIZE, "write");
        int have = 0;
        while (have < SIZE) {
            ssize_t n = read(fd, reply + have, (size_t)(SIZE - have));
            check(n > 0, "read");
            have += (int)n;
        }
        bytes += have;
        sum += reply[i % SIZE];
    }
    close(fd);
    printf("rounds %d bytes %ld sum %ld\n", rounds, bytes, sum);
}
