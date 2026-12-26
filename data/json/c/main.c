// json: input.json parsed into a tree (a hand-written recursive-descent
// parser: C has no JSON library), the tree walked (how many objects,
// arrays, numbers and their sum, strings and their bytes, booleans and
// nulls), then written back as minified JSON (into a growing buffer), whose
// length is printed.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { JNULL, JBOOL, JNUM, JFLOAT, JSTR, JARR, JOBJ };

typedef struct J J;
struct J {
  int kind;
  long long n;      // JBOOL, JNUM
  double f;         // JFLOAT
  char *s;          // JSTR
  size_t len;       // JSTR: bytes; JARR, JOBJ: items
  J *items;         // JARR, JOBJ
  char **keys;      // JOBJ
  size_t *keylens;  // JOBJ
};

static const char *p;

static void ws(void) { while (*p == ' ' || *p == '\n' || *p == '\t' || *p == '\r') p++; }

static void fail(const char *why) { fprintf(stderr, "bad json: %s\n", why); exit(1); }

static void put_utf8(char *out, size_t *n, unsigned cp) {
  if (cp < 0x80) out[(*n)++] = (char)cp;
  else if (cp < 0x800) { out[(*n)++] = (char)(0xC0 | cp >> 6); out[(*n)++] = (char)(0x80 | (cp & 0x3F)); }
  else if (cp < 0x10000) { out[(*n)++] = (char)(0xE0 | cp >> 12); out[(*n)++] = (char)(0x80 | (cp >> 6 & 0x3F)); out[(*n)++] = (char)(0x80 | (cp & 0x3F)); }
  else { out[(*n)++] = (char)(0xF0 | cp >> 18); out[(*n)++] = (char)(0x80 | (cp >> 12 & 0x3F)); out[(*n)++] = (char)(0x80 | (cp >> 6 & 0x3F)); out[(*n)++] = (char)(0x80 | (cp & 0x3F)); }
}

static unsigned hex4(void) {
  unsigned v = 0;
  for (int i = 0; i < 4; i++) {
    char c = *p++;
    v = v * 16 + (c >= '0' && c <= '9' ? c - '0' : c >= 'a' && c <= 'f' ? c - 'a' + 10 : c >= 'A' && c <= 'F' ? c - 'A' + 10 : (fail("hex"), 0));
  }
  return v;
}

// (a string's bytes, *p after its opening quote)
static char *string(size_t *len) {
  const char *start = p;
  while (*p != '"' && *p != '\\') { if (!*p) fail("string"); p++; }
  if (*p == '"') {  // (no escape: copied at once)
    size_t n = (size_t)(p - start);
    char *s = malloc(n + 1);
    memcpy(s, start, n); s[n] = 0;
    p++;
    *len = n;
    return s;
  }
  size_t cap = (size_t)(p - start) + 16, n = 0;
  p = start;
  char *s = malloc(cap);
  for (;;) {
    if (n + 4 >= cap) s = realloc(s, cap *= 2);
    char c = *p++;
    if (!c) fail("string");
    if (c == '"') break;
    if (c != '\\') { s[n++] = c; continue; }
    switch (c = *p++) {
      case 'n': s[n++] = '\n'; break;
      case 't': s[n++] = '\t'; break;
      case 'r': s[n++] = '\r'; break;
      case 'b': s[n++] = '\b'; break;
      case 'f': s[n++] = '\f'; break;
      case 'u': {
        unsigned cp = hex4();
        if (cp >= 0xD800 && cp < 0xDC00 && p[0] == '\\' && p[1] == 'u') { p += 2; cp = 0x10000 + ((cp - 0xD800) << 10) + (hex4() - 0xDC00); }
        put_utf8(s, &n, cp);
        break;
      }
      default: s[n++] = c;
    }
  }
  s[n] = 0;
  *len = n;
  return s;
}

static void value(J *v);

static void value(J *v) {
  ws();
  memset(v, 0, sizeof *v);
  char c = *p;
  if (c == '{') {
    p++;
    v->kind = JOBJ;
    size_t cap = 0;
    ws();
    if (*p == '}') { p++; return; }
    for (;;) {
      ws();
      if (*p++ != '"') fail("key");
      if (v->len == cap) {
        cap = cap ? cap * 2 : 8;
        v->items = realloc(v->items, cap * sizeof(J));
        v->keys = realloc(v->keys, cap * sizeof(char *));
        v->keylens = realloc(v->keylens, cap * sizeof(size_t));
      }
      v->keys[v->len] = string(&v->keylens[v->len]);
      ws();
      if (*p++ != ':') fail("colon");
      value(&v->items[v->len++]);
      ws();
      if (*p == ',') { p++; continue; }
      if (*p++ != '}') fail("object");
      return;
    }
  } else if (c == '[') {
    p++;
    v->kind = JARR;
    size_t cap = 0;
    ws();
    if (*p == ']') { p++; return; }
    for (;;) {
      if (v->len == cap) { cap = cap ? cap * 2 : 8; v->items = realloc(v->items, cap * sizeof(J)); }
      value(&v->items[v->len++]);
      ws();
      if (*p == ',') { p++; continue; }
      if (*p++ != ']') fail("array");
      return;
    }
  } else if (c == '"') {
    p++;
    v->kind = JSTR;
    v->s = string(&v->len);
  } else if (c == 't' && !strncmp(p, "true", 4)) { p += 4; v->kind = JBOOL; v->n = 1; }
  else if (c == 'f' && !strncmp(p, "false", 5)) { p += 5; v->kind = JBOOL; v->n = 0; }
  else if (c == 'n' && !strncmp(p, "null", 4)) { p += 4; v->kind = JNULL; }
  else if (c == '-' || (c >= '0' && c <= '9')) {
    const char *start = p;
    if (*p == '-') p++;
    while (*p >= '0' && *p <= '9') p++;
    if (*p == '.' || *p == 'e' || *p == 'E') { v->kind = JFLOAT; v->f = strtod(start, (char **)&p); }
    else { v->kind = JNUM; v->n = strtoll(start, NULL, 10); }
  } else fail("value");
}

typedef struct { long long objects, arrays, numbers, sum, strings, bytes, bools, nulls; } Tally;

static void walk(const J *v, Tally *t) {
  switch (v->kind) {
    case JNULL: t->nulls++; break;
    case JBOOL: t->bools++; break;
    case JNUM: t->numbers++; t->sum += v->n; break;
    case JFLOAT: t->numbers++; t->sum += (long long)v->f; break;
    case JSTR: t->strings++; t->bytes += (long long)v->len; break;
    case JARR: t->arrays++; for (size_t i = 0; i < v->len; i++) walk(&v->items[i], t); break;
    case JOBJ: t->objects++; for (size_t i = 0; i < v->len; i++) walk(&v->items[i], t); break;
  }
}

typedef struct { char *b; size_t n, cap; } Buf;

static void need(Buf *o, size_t k) { if (o->n + k > o->cap) { while (o->n + k > o->cap) o->cap = o->cap ? o->cap * 2 : 1 << 16; o->b = realloc(o->b, o->cap); } }
static void put(Buf *o, const char *s, size_t k) { need(o, k); memcpy(o->b + o->n, s, k); o->n += k; }

static void quoted(Buf *o, const char *s, size_t len) {
  need(o, len * 6 + 2);
  o->b[o->n++] = '"';
  for (size_t i = 0; i < len; i++) {
    unsigned char c = (unsigned char)s[i];
    if (c == '"' || c == '\\') { o->b[o->n++] = '\\'; o->b[o->n++] = (char)c; }
    else if (c < 0x20) o->n += (size_t)sprintf(o->b + o->n, c == '\n' ? "\\n" : c == '\t' ? "\\t" : c == '\r' ? "\\r" : "\\u%04x", c);
    else o->b[o->n++] = (char)c;
  }
  o->b[o->n++] = '"';
}

static void emit(Buf *o, const J *v) {
  char num[32];
  switch (v->kind) {
    case JNULL: put(o, "null", 4); break;
    case JBOOL: v->n ? put(o, "true", 4) : put(o, "false", 5); break;
    case JNUM: put(o, num, (size_t)snprintf(num, sizeof num, "%lld", v->n)); break;
    case JFLOAT: put(o, num, (size_t)snprintf(num, sizeof num, "%.17g", v->f)); break;
    case JSTR: quoted(o, v->s, v->len); break;
    case JARR:
      put(o, "[", 1);
      for (size_t i = 0; i < v->len; i++) { if (i) put(o, ",", 1); emit(o, &v->items[i]); }
      put(o, "]", 1);
      break;
    case JOBJ:
      put(o, "{", 1);
      for (size_t i = 0; i < v->len; i++) {
        if (i) put(o, ",", 1);
        quoted(o, v->keys[i], v->keylens[i]);
        put(o, ":", 1);
        emit(o, &v->items[i]);
      }
      put(o, "}", 1);
      break;
  }
}

int main(void) {
  FILE *f = fopen("input.json", "rb");
  if (!f) { puts("no input.json"); return 1; }
  fseek(f, 0, SEEK_END); long len = ftell(f); fseek(f, 0, SEEK_SET);
  char *text = malloc((size_t)len + 1);
  if (fread(text, 1, (size_t)len, f) != (size_t)len) return 1;
  text[len] = 0;
  fclose(f);
  p = text;
  J root;
  value(&root);
  Tally t = {0};
  walk(&root, &t);
  Buf o = {0};
  emit(&o, &root);
  printf("objects %lld arrays %lld numbers %lld sum %lld strings %lld bytes %lld bools %lld nulls %lld\nlength %zu\n",
         t.objects, t.arrays, t.numbers, t.sum, t.strings, t.bytes, t.bools, t.nulls, o.n);
  return 0;
}
