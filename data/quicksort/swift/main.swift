// quicksort: N Ints (x = x * 48271 % 2147483647 from 5, each x % 1e9)
// sorted in place by a hand-written quicksort: median of three, Hoare
// partition, insertion sort below 16 elements.  Then the first, median and
// last, the number of distinct values and the sum of (i + 1) * a[i] mod
// 1e9+7.  A var [Int] passed inout, a[i] and swapAt.
let n = 5_000_000
let p = 1_000_000_007

func insertion(_ a: inout [Int], _ lo: Int, _ hi: Int) {
    for k in stride(from: lo + 1, through: hi, by: 1) {
        let v = a[k]
        var m = k - 1
        while m >= lo && a[m] > v {
            a[m + 1] = a[m]
            m -= 1
        }
        a[m + 1] = v
    }
}

func quicksort(_ a: inout [Int], _ lo: Int, _ hi: Int) {
    if hi - lo < 16 {
        insertion(&a, lo, hi)
        return
    }
    let mid = lo + (hi - lo) / 2
    if a[mid] < a[lo] { a.swapAt(lo, mid) }
    if a[hi] < a[lo] { a.swapAt(lo, hi) }
    if a[hi] < a[mid] { a.swapAt(mid, hi) }
    let pivot = a[mid]
    var i = lo - 1, j = hi + 1
    while true {
        repeat { i += 1 } while a[i] < pivot
        repeat { j -= 1 } while a[j] > pivot
        if i >= j { break }
        a.swapAt(i, j)
    }
    quicksort(&a, lo, j)
    quicksort(&a, j + 1, hi)
}

func main() {
    var x = 5
    var a = [Int](repeating: 0, count: n)
    for i in 0..<n {
        x = x * 48271 % 2147483647
        a[i] = x % 1_000_000_000
    }
    quicksort(&a, 0, n - 1)
    var distinct = 1, check = 0
    for (i, v) in a.enumerated() {
        if i > 0 && v != a[i - 1] { distinct += 1 }
        check = (check + (i + 1) * v) % p
    }
    print("n \(n)\nfirst \(a[0])\nmedian \(a[n / 2])\nlast \(a[n - 1])\ndistinct \(distinct)\ncheck \(check)")
}

main()
