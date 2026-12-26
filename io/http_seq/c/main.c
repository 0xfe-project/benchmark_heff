// http_seq: N GETs of BASE/item/I, one after another, by libcurl (one
// easy handle: its connection kept alive): the bodies' bytes added up.
#include <curl/curl.h>
#include <stdio.h>
#include <stdlib.h>

static size_t count(char *p, size_t size, size_t n, void *acc) {
  (void)p;
  *(long long *)acc += (long long)(size * n);
  return size * n;
}

int main(int argc, char **argv) {
  if (argc < 3) { puts("main BASE N"); return 1; }
  int n = atoi(argv[2]);
  curl_global_init(CURL_GLOBAL_DEFAULT);
  CURL *h = curl_easy_init();
  long long bytes = 0;
  char url[512];
  curl_easy_setopt(h, CURLOPT_WRITEFUNCTION, count);
  curl_easy_setopt(h, CURLOPT_WRITEDATA, &bytes);
  curl_easy_setopt(h, CURLOPT_TCP_NODELAY, 1L);
  for (int i = 0; i < n; i++) {
    snprintf(url, sizeof url, "%s/item/%d", argv[1], i);
    curl_easy_setopt(h, CURLOPT_URL, url);
    if (curl_easy_perform(h) != CURLE_OK) { fprintf(stderr, "fetch failed: %s\n", url); return 1; }
  }
  curl_easy_cleanup(h);
  curl_global_cleanup();
  printf("requests %d bytes %lld\n", n, bytes);
  return 0;
}
