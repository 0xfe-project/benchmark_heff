// str_runes: decode UTF-8 by hand, PASSES times over the input.
#include <stdio.h>
#include <stdlib.h>
#define PASSES 8
int main(void) {
  FILE *f = fopen("input.txt", "rb");
  if (!f) { puts("no input.txt"); return 1; }
  fseek(f, 0, SEEK_END); long len = ftell(f); fseek(f, 0, SEEK_SET);
  unsigned char *s = malloc(len);
  if (fread(s, 1, len, f) != (size_t)len) return 1;
  fclose(f);
  long n = 0, k = 0, sum = 0;
  for (int p = 0; p < PASSES; p++) {
    for (long i = 0; i < len;) {
      unsigned c = s[i];
      if (c < 0x80) { i++; n++; continue; }
      unsigned cp; int w;
      if (c < 0xE0) { cp = c & 0x1F; w = 2; }
      else if (c < 0xF0) { cp = c & 0x0F; w = 3; }
      else { cp = c & 0x07; w = 4; }
      for (int j = 1; j < w; j++) cp = (cp << 6) | (s[i + j] & 0x3F);
      i += w; n++; k++; sum += cp;
    }
  }
  printf("runes %ld\nnonascii %ld\ncpsum %ld\n", n, k, sum);
  return 0;
}
