// state_count: the state is a local mutable variable.
let n = 80_000_000

func main() {
    var s = 1
    for i in 0..<n {
        s = (s * 31 + i) % 1000003
    }
    print("state \(s)")
}

main()
