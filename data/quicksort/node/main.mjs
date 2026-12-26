// quicksort: N Ints (x = x * 48271 % 2147483647 from 5, each x % 1e9)
// sorted in place by a hand-written quicksort: median of three, Hoare
// partition, insertion sort below 16 elements.  Then the first, median and
// last, the number of distinct values and the sum of (i + 1) * a[i] mod
// 1e9+7.  A plain Array of numbers (x * 48271 < 2^53, (i + 1) * a[i] too).
const N = 5000000;
const P = 1000000007;

function insertion(a, lo, hi) {
  for (let k = lo + 1; k <= hi; k++) {
    const v = a[k];
    let m = k - 1;
    while (m >= lo && a[m] > v) { a[m + 1] = a[m]; m--; }
    a[m + 1] = v;
  }
}

function swap(a, i, j) { const t = a[i]; a[i] = a[j]; a[j] = t; }

function quicksort(a, lo, hi) {
  if (hi - lo < 16) { insertion(a, lo, hi); return; }
  const mid = lo + Math.floor((hi - lo) / 2);
  if (a[mid] < a[lo]) swap(a, lo, mid);
  if (a[hi] < a[lo]) swap(a, lo, hi);
  if (a[hi] < a[mid]) swap(a, mid, hi);
  const p = a[mid];
  let i = lo - 1, j = hi + 1;
  for (;;) {
    do i++; while (a[i] < p);
    do j--; while (a[j] > p);
    if (i >= j) break;
    swap(a, i, j);
  }
  quicksort(a, lo, j);
  quicksort(a, j + 1, hi);
}

const a = new Array(N);
let x = 5;
for (let i = 0; i < N; i++) { x = (x * 48271) % 2147483647; a[i] = x % 1000000000; }
quicksort(a, 0, N - 1);
let distinct = 1;
let check = 0;
for (let i = 0; i < N; i++) {
  if (i > 0 && a[i] !== a[i - 1]) distinct++;
  check = (check + (i + 1) * a[i]) % P;
}
console.log(`n ${N}\nfirst ${a[0]}\nmedian ${a[N >> 1]}\nlast ${a[N - 1]}\ndistinct ${distinct}\ncheck ${check}`);
