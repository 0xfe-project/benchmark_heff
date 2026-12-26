// particles: an Array of structs, each moved in place by a mutating method.
let count = 1000
let steps = 400_000

struct P {
    var x, y, vx, vy, hits: Int

    mutating func step() {
        vy -= 1
        x += vx
        y += vy
        if x < 0 { x = -x; vx = -vx; hits += 1 }
        else if x >= 100000 { x = 199998 - x; vx = -vx; hits += 1 }
        if y < 0 { y = -y; vy = (-vy) * 9 / 10; hits += 1 }
    }
}

func run() -> Int {
    var ps = (0..<count).map { k in
        P(x: k * 7919 % 100000, y: k * 104729 % 100000, vx: k % 201 - 100, vy: k % 151 - 75, hits: 0)
    }
    for _ in 0..<steps {
        for i in ps.indices { ps[i].step() }
    }
    return ps.reduce(0) { $0 + $1.x + 3 * $1.y + 7 * $1.hits + abs($1.vx) + abs($1.vy) }
}

print("check \(run())")
