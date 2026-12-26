// stats_stream: N MINSTD samples folded into running statistics: a Stats
// struct mutated in place, an array of CatStats structs, a histogram array,
// and a ring buffer for the sliding window.
#include <stdint.h>
#include <stdio.h>

#define N 100000000
#define W 1000
#define P 1000000007LL

typedef struct {
    int64_t count, total, sumsq, minv, maxv, run, longest, lastv;
} Stats;

typedef struct {
    int64_t n, sum, maxv;
} CatStats;

static void stats_add(Stats *s, int64_t v) {
    s->count += 1;
    s->total += v;
    s->sumsq = (s->sumsq + v * v) % P;
    if (v < s->minv) s->minv = v;
    if (v > s->maxv) s->maxv = v;
    s->run = v > s->lastv ? s->run + 1 : 1;
    if (s->run > s->longest) s->longest = s->run;
    s->lastv = v;
}

static void cat_add(CatStats *c, int64_t v) {
    c->n += 1;
    c->sum += v;
    if (v > c->maxv) c->maxv = v;
}

int main(void) {
    Stats st = {0, 0, 0, 10000, -1, 0, 0, -1};
    CatStats cats[16];
    for (int c = 0; c < 16; c++) cats[c] = (CatStats){0, 0, -1};
    int64_t hist[100] = {0};
    int64_t ring[W] = {0};
    int head = 0, len = 0;
    int64_t wsum = 0, wtotal = 0, wmax = 0;
    int64_t x = 3;
    for (int i = 0; i < N; i++) {
        x = x * 48271 % 2147483647;
        int64_t v = x % 10000;
        int c = (int)(x / 10000 % 16);
        stats_add(&st, v);
        cat_add(&cats[c], v);
        hist[v / 100] += 1;
        if (len == W) wsum -= ring[head];
        else len += 1;
        ring[head] = v;
        head = (head + 1) % W;
        wsum += v;
        if (len == W) {
            wtotal = (wtotal + wsum) % P;
            if (wsum > wmax) wmax = wsum;
        }
    }
    int64_t k = 0;
    for (int c = 0; c < 16; c++) k = (k + (c + 1) * ((cats[c].n + cats[c].sum % P + cats[c].maxv) % P)) % P;
    int64_t h = 0;
    for (int b = 0; b < 100; b++) h = (h + (b + 1) * hist[b]) % P;
    printf("count %lld\ntotal %lld\nsumsq %lld\nmin %lld\nmax %lld\nlongest %lld\ncats %lld\nhist %lld\nwtotal %lld\nwmax %lld\n",
           (long long)st.count, (long long)st.total, (long long)st.sumsq, (long long)st.minv, (long long)st.maxv,
           (long long)st.longest, (long long)k, (long long)h, (long long)wtotal, (long long)wmax);
    return 0;
}
