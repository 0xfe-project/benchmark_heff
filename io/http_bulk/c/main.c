// http_bulk: M GETs of BASE/blob/SIZE, one after another, by libcurl (one
// easy handle, kept alive), each body gathered: the bodies' bytes added
// up, and of each its first, middle and last byte.
#include <curl/curl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { unsigned char *s; size_t n, cap; } Buf;

static size_t gather(char *p, size_t size, size_t n, void *u) {
  Buf *b = u;
  size_t k = size * n;
  if (b->n + k > b->cap) {
    while (b->n + k > b->cap) b->cap = b->cap ? b->cap * 2 : 1 << 16;
    b->s = realloc(b->s, b->cap);
  }
  memcpy(b->s + b->n, p, k);
  b->n += k;
  return k;
}

int main(int argc, char **argv) {
  if (argc < 4) { puts("main BASE M SIZE"); return 1; }
  int m = atoi(argv[2]);
  char url[512];
  snprintf(url, sizeof url, "%s/blob/%s", argv[1], argv[3]);
  curl_global_init(CURL_GLOBAL_DEFAULT);
  CURL *h = curl_easy_init();
  Buf b = {0};
  curl_easy_setopt(h, CURLOPT_URL, url);
  curl_easy_setopt(h, CURLOPT_WRITEFUNCTION, gather);
  curl_easy_setopt(h, CURLOPT_WRITEDATA, &b);
  long long bytes = 0, sample = 0;
  for (int i = 0; i < m; i++) {
    b.n = 0;
    if (curl_easy_perform(h) != CURLE_OK) { fprintf(stderr, "fetch failed\n"); return 1; }
    bytes += (long long)b.n;
    if (b.n) sample += b.s[0] + b.s[b.n / 2] + b.s[b.n - 1];
  }
  curl_easy_cleanup(h);
  curl_global_cleanup();
  printf("requests %d bytes %lld sample %lld\n", m, bytes, sample);
  return 0;
}
