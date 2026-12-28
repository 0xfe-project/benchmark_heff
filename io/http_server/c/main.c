#define _GNU_SOURCE
#include <arpa/inet.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/socket.h>
#include <unistd.h>

#define GREETING "Hello, World!"

enum { CAPACITY = 65536 };

typedef struct {
    int fd;
    size_t start, end;
    char data[CAPACITY];
} Connection;

typedef struct {
    char target[256];
    int close;
} Request;

static void check(int ok, const char *what) {
    if (!ok) {
        perror(what);
        exit(1);
    }
}

static int read_request(Connection *c, Request *request) {
    char *stop;
    while (!(stop = memmem(c->data + c->start, c->end - c->start, "\r\n\r\n", 4))) {
        if (c->start > 0) {
            memmove(c->data, c->data + c->start, c->end - c->start);
            c->end -= c->start;
            c->start = 0;
        }
        if (c->end == CAPACITY) return 0;
        ssize_t n = read(c->fd, c->data + c->end, CAPACITY - c->end);
        if (n <= 0) return 0;
        c->end += (size_t)n;
    }
    char *line = c->data + c->start;
    char *line_end = memmem(line, (size_t)(stop + 2 - line), "\r\n", 2);
    c->start = (size_t)(stop + 4 - c->data);
    *line_end = 0;
    if (sscanf(line, "GET %255s HTTP/1.1", request->target) != 1) return 0;
    request->close = 0;
    for (line = line_end + 2; line < stop; line = line_end + 2) {
        line_end = memmem(line, (size_t)(stop + 2 - line), "\r\n", 2);
        *line_end = 0;
        char *colon = strchr(line, ':');
        if (!colon) return 0;
        *colon = 0;
        char *value = colon + 1 + strspn(colon + 1, " \t");
        if (!strcasecmp(line, "connection") && !strcasecmp(value, "close")) request->close = 1;
    }
    return 1;
}

static void respond(int fd, const char *status, const char *type, const char *body, size_t length) {
    char out[512];
    int n = snprintf(out, sizeof out, "HTTP/1.1 %s\r\nContent-Type: %s\r\nContent-Length: %zu\r\n\r\n%.*s", status, type, length, (int)length, body);
    check(write(fd, out, (size_t)n) == n, "write");
}

int main(int argc, char **argv) {
    if (argc < 2) {
        puts("main PORT");
        return 1;
    }
    int listener = socket(AF_INET, SOCK_STREAM, 0), on = 1;
    check(listener >= 0, "socket");
    setsockopt(listener, SOL_SOCKET, SO_REUSEADDR, &on, sizeof on);
    struct sockaddr_in address = {.sin_family = AF_INET, .sin_port = htons((uint16_t)atoi(argv[1])), .sin_addr.s_addr = htonl(INADDR_LOOPBACK)};
    check(bind(listener, (struct sockaddr *)&address, sizeof address) == 0, "bind");
    check(listen(listener, 128) == 0, "listen");

    static Connection c;
    Request request;
    long plaintext = 0, json = 0, bytes = 0;
    for (;;) {
        c.fd = accept(listener, NULL, NULL);
        check(c.fd >= 0, "accept");
        setsockopt(c.fd, IPPROTO_TCP, TCP_NODELAY, &on, sizeof on);
        c.start = c.end = 0;
        while (read_request(&c, &request)) {
            if (!strcmp(request.target, "/plaintext")) {
                respond(c.fd, "200 OK", "text/plain", GREETING, strlen(GREETING));
                plaintext++;
                bytes += (long)strlen(GREETING);
            } else if (!strncmp(request.target, "/json/", 6)) {
                char body[128];
                int n = snprintf(body, sizeof body, "{\"id\":%d,\"message\":\"%s\"}", atoi(request.target + 6), GREETING);
                respond(c.fd, "200 OK", "application/json", body, (size_t)n);
                json++;
                bytes += n;
            } else if (!strcmp(request.target, "/quit")) {
                printf("plaintext %ld json %ld bytes %ld\n", plaintext, json, bytes);
                return 0;
            } else {
                respond(c.fd, "404 Not Found", "text/plain", "not found", 9);
            }
            if (request.close) break;
        }
        close(c.fd);
    }
}
