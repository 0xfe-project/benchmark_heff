// quicksort: N Ints (x = x * 48271 % 2147483647 from 5, each x % 1e9)
// sorted in place by a hand-written quicksort: median of three, Hoare
// partition, insertion sort below 16 elements.  Then the first, median and
// last, the number of distinct values and the sum of (i + 1) * a[i] mod
// 1e9+7.  A Vec<i64>, sorted as a &mut [i64] (indexing, .swap).
const N: usize = 5_000_000;
const P: i64 = 1_000_000_007;

fn insertion(a: &mut [i64], lo: usize, hi: usize) {
    for k in lo + 1..=hi {
        let v = a[k];
        let mut m = k;
        while m > lo && a[m - 1] > v {
            a[m] = a[m - 1];
            m -= 1;
        }
        a[m] = v;
    }
}

fn quicksort(a: &mut [i64], lo: usize, hi: usize) {
    if hi - lo < 16 {
        insertion(a, lo, hi);
        return;
    }
    let mid = lo + (hi - lo) / 2;
    if a[mid] < a[lo] { a.swap(lo, mid); }
    if a[hi] < a[lo] { a.swap(lo, hi); }
    if a[hi] < a[mid] { a.swap(mid, hi); }
    let p = a[mid];
    // (i, j one past where they start, as usize cannot go below 0)
    let mut i = lo;
    let mut j = hi + 1;
    loop {
        while a[i] < p { i += 1; }
        j -= 1;
        while a[j] > p { j -= 1; }
        if i >= j { break; }
        a.swap(i, j);
        i += 1;
    }
    quicksort(a, lo, j);
    quicksort(a, j + 1, hi);
}

fn main() {
    let mut a = vec![0i64; N];
    let mut x: i64 = 5;
    for v in a.iter_mut() {
        x = x * 48271 % 2147483647;
        *v = x % 1_000_000_000;
    }
    quicksort(&mut a, 0, N - 1);
    let mut distinct = 1;
    let mut check: i64 = 0;
    for (i, &v) in a.iter().enumerate() {
        if i > 0 && v != a[i - 1] { distinct += 1; }
        check = (check + (i as i64 + 1) * v) % P;
    }
    println!("n {}\nfirst {}\nmedian {}\nlast {}\ndistinct {}\ncheck {}", N, a[0], a[N / 2], a[N - 1], distinct, check);
}
