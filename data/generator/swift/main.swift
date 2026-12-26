// generator: each generator a lazy sequence(state:next:) (a closure over
// its own state, returning nil when done), the two zipped.
let n = 80_000_000

func squares() -> UnfoldSequence<Int, Int> {
    sequence(state: 0) { i in
        if i >= n { return nil }
        let v = (i * i) % 1000
        i += 1
        return v
    }
}

func randoms() -> UnfoldSequence<Int, (Int, Int)> {
    sequence(state: (0, 42)) { st in
        if st.0 >= n { return nil }
        st.1 = st.1 * 48271 % 2147483647
        st.0 += 1
        return st.1 % 1000
    }
}

func main() {
    var sum = 0, above = 0
    for (x, y) in zip(squares(), randoms()) {
        sum += x * y
        if x > y { above += 1 }
    }
    print("sum \(sum)\nabove \(above)")
}

main()
