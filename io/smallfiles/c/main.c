// smallfiles: N small files made in DIR (file i: "file i\n", i % 50 + 1
// times), the directory listed (sorted), each read back, each removed,
// and DIR removed.  `main DIR N`.
#include <dirent.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static int cmp(const void *a, const void *b) { return strcmp(*(char *const *)a, *(char *const *)b); }

int main(int argc, char **argv) {
  if (argc < 3) { puts("main DIR N"); return 1; }
  const char *dir = argv[1];
  int n = atoi(argv[2]);
  mkdir(dir, 0777);
  char path[4096], content[8192];
  int written = 0;
  for (int i = 0; i < n; i++) {
    char piece[32];
    int pl = snprintf(piece, sizeof piece, "file %d\n", i), len = 0;
    for (int k = 0; k < i % 50 + 1; k++) { memcpy(content + len, piece, pl); len += pl; }
    snprintf(path, sizeof path, "%s/f%d.txt", dir, i);
    FILE *f = fopen(path, "wb");
    if (!f) continue;
    int ok = fwrite(content, 1, len, f) == (size_t)len;
    if (fclose(f) == 0 && ok) written++;
  }
  DIR *d = opendir(dir);
  int cap = 64, m = 0;
  char **names = malloc(cap * sizeof(char *));
  struct dirent *e;
  while ((e = readdir(d))) {
    if (!strcmp(e->d_name, ".") || !strcmp(e->d_name, "..")) continue;
    if (m == cap) names = realloc(names, (cap *= 2) * sizeof(char *));
    names[m++] = strdup(e->d_name);
  }
  closedir(d);
  qsort(names, m, sizeof(char *), cmp);
  long long bytes = 0;
  char buf[65536];
  for (int i = 0; i < m; i++) {
    snprintf(path, sizeof path, "%s/%s", dir, names[i]);
    FILE *f = fopen(path, "rb");
    if (!f) continue;
    size_t got;
    while ((got = fread(buf, 1, sizeof buf, f)) > 0) bytes += got;
    fclose(f);
  }
  int removed = 0;
  for (int i = 0; i < m; i++) {
    snprintf(path, sizeof path, "%s/%s", dir, names[i]);
    if (unlink(path) == 0) removed++;
    free(names[i]);
  }
  free(names);
  rmdir(dir);
  printf("files %d listed %d bytes %lld removed %d\n", written, m, bytes, removed);
  return 0;
}
