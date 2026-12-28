let ROUNDS = 1000
let COUNT = 10000
let IDLE = 0
let WORKER = 1
let HANDLER_A = 2
let HANDLER_B = 3
let DEVICE_A = 4
let DEVICE_B = 5

enum Kind { case data, work }

final class Packet {
    var link: Packet?
    var dest: Int
    let kind: Kind
    var index = 0
    var letters = [0, 0, 0, 0]

    init(link: Packet?, dest: Int, kind: Kind) {
        self.link = link
        self.dest = dest
        self.kind = kind
    }

    func append(to queue: Packet?) -> Packet {
        link = nil
        guard let queue else { return self }
        var last = queue
        while let next = last.link { last = next }
        last.link = self
        return queue
    }
}

protocol Task: AnyObject {
    func run(_ s: Scheduler, _ packet: Packet?) -> Tcb?
    func trace() -> Int
}

extension Task {
    func trace() -> Int { 0 }
}

final class Tcb {
    let link: Tcb?
    let id: Int
    let priority: Int
    var held = false
    var waiting: Bool
    var pending: Bool
    var queue: Packet?
    let task: any Task

    init(link: Tcb?, id: Int, queue: Packet?, task: any Task) {
        self.link = link
        self.id = id
        self.priority = id * 1000
        self.waiting = id != IDLE
        self.pending = queue != nil
        self.queue = queue
        self.task = task
    }
}

final class Scheduler {
    var blocks: [Tcb] = []
    var current: Tcb!
    var queued = 0
    var holds = 0

    func add(_ id: Int, _ queue: Packet?, _ task: any Task) {
        blocks.append(Tcb(link: blocks.last, id: id, queue: queue, task: task))
    }

    func suspend() -> Tcb? {
        current.waiting = true
        return current
    }

    func hold() -> Tcb? {
        holds += 1
        current.held = true
        return current.link
    }

    func release(_ id: Int) -> Tcb? {
        let t = blocks[id]
        t.held = false
        return t.priority > current.priority ? t : current
    }

    func send(_ packet: Packet) -> Tcb? {
        let t = blocks[packet.dest]
        queued += 1
        packet.dest = current.id
        let first = t.queue == nil
        t.queue = packet.append(to: t.queue)
        if first {
            t.pending = true
            if t.priority > current.priority { return t }
        }
        return current
    }

    func schedule() {
        var next = blocks.last
        while let t = next {
            if t.held || (t.waiting && !t.pending) {
                next = t.link
                continue
            }
            current = t
            var packet: Packet?
            if t.waiting {
                packet = t.queue
                t.queue = packet!.link
                t.waiting = false
                t.pending = t.queue != nil
            }
            next = t.task.run(self, packet)
        }
    }
}

final class Idle: Task {
    var seed = 1
    var count = COUNT

    func run(_ s: Scheduler, _ packet: Packet?) -> Tcb? {
        count -= 1
        if count == 0 { return s.hold() }
        if seed & 1 == 0 {
            seed >>= 1
            return s.release(DEVICE_A)
        }
        seed = (seed >> 1) ^ 0xD008
        return s.release(DEVICE_B)
    }

    func trace() -> Int { seed }
}

final class Worker: Task {
    var target = HANDLER_A
    var letter: Int

    init(letter: Int) { self.letter = letter }

    func run(_ s: Scheduler, _ packet: Packet?) -> Tcb? {
        guard let packet else { return s.suspend() }
        target = target == HANDLER_A ? HANDLER_B : HANDLER_A
        packet.dest = target
        packet.index = 0
        for i in 0..<4 {
            letter += 1
            if letter > 26 { letter = 1 }
            packet.letters[i] = letter
        }
        return s.send(packet)
    }

    func trace() -> Int { letter }
}

final class Handler: Task {
    var works: Packet?
    var datas: Packet?

    func run(_ s: Scheduler, _ packet: Packet?) -> Tcb? {
        if let packet {
            if packet.kind == .work { works = packet.append(to: works) } else { datas = packet.append(to: datas) }
        }
        if let work = works {
            if work.index == 4 {
                works = work.link
                return s.send(work)
            }
            if let data = datas {
                datas = data.link
                data.index = work.letters[work.index]
                work.index += 1
                return s.send(data)
            }
        }
        return s.suspend()
    }
}

final class Device: Task {
    var held: Packet?

    func run(_ s: Scheduler, _ packet: Packet?) -> Tcb? {
        if packet != nil {
            held = packet
            return s.hold()
        }
        guard let kept = held else { return s.suspend() }
        held = nil
        return s.send(kept)
    }
}

func packets(_ n: Int, _ dest: Int, _ kind: Kind) -> Packet? {
    var queue: Packet?
    for _ in 0..<n { queue = Packet(link: queue, dest: dest, kind: kind) }
    return queue
}

func simulate(_ round: Int) -> Scheduler {
    let s = Scheduler()
    s.add(IDLE, nil, Idle())
    s.add(WORKER, packets(2, WORKER, .work), Worker(letter: round % 26))
    s.add(HANDLER_A, packets(3, DEVICE_A, .data), Handler())
    s.add(HANDLER_B, packets(3, DEVICE_B, .data), Handler())
    s.add(DEVICE_A, nil, Device())
    s.add(DEVICE_B, nil, Device())
    s.schedule()
    return s
}

func main() {
    var queued = 0
    var holds = 0
    var check = 0
    for round in 0..<ROUNDS {
        let s = simulate(round)
        queued += s.queued
        holds += s.holds
        check = (check * 31 + s.blocks.reduce(0) { $0 + $1.task.trace() }) % 1000000007
    }
    print("queued \(queued)\nholds \(holds)\ncheck \(check)")
}

main()
