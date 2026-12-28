ROUNDS = 1000
COUNT = 10000
IDLE, WORKER, HANDLER_A, HANDLER_B, DEVICE_A, DEVICE_B = range(6)
DATA, WORK = range(2)


class Packet:
    __slots__ = ("link", "dest", "kind", "index", "letters")

    def __init__(self, link, dest, kind):
        self.link = link
        self.dest = dest
        self.kind = kind
        self.index = 0
        self.letters = [0] * 4

    def append_to(self, queue):
        self.link = None
        if queue is None:
            return self
        last = queue
        while last.link is not None:
            last = last.link
        last.link = self
        return queue


class Tcb:
    __slots__ = ("link", "id", "priority", "held", "waiting", "pending", "queue", "task")

    def __init__(self, link, id, queue, task):
        self.link = link
        self.id = id
        self.priority = id * 1000
        self.held = False
        self.waiting = id != IDLE
        self.pending = queue is not None
        self.queue = queue
        self.task = task


class Scheduler:
    __slots__ = ("blocks", "list", "current", "queued", "holds")

    def __init__(self):
        self.blocks = []
        self.list = None
        self.current = None
        self.queued = 0
        self.holds = 0

    def add(self, id, queue, task):
        self.list = Tcb(self.list, id, queue, task)
        self.blocks.append(self.list)

    def suspend(self):
        self.current.waiting = True
        return self.current

    def hold(self):
        self.holds += 1
        self.current.held = True
        return self.current.link

    def release(self, id):
        t = self.blocks[id]
        t.held = False
        return t if t.priority > self.current.priority else self.current

    def send(self, p):
        t = self.blocks[p.dest]
        current = self.current
        self.queued += 1
        p.dest = current.id
        first = t.queue is None
        t.queue = p.append_to(t.queue)
        if first:
            t.pending = True
            if t.priority > current.priority:
                return t
        return current

    def schedule(self):
        self.current = self.list
        while (t := self.current) is not None:
            if t.held or (t.waiting and not t.pending):
                self.current = t.link
                continue
            p = None
            if t.waiting:
                p = t.queue
                t.queue = p.link
                t.waiting = False
                t.pending = t.queue is not None
            self.current = t.task.run(self, p)


class Idle:
    __slots__ = ("seed", "count")

    def __init__(self):
        self.seed = 1
        self.count = COUNT

    def run(self, s, p):
        self.count -= 1
        if self.count == 0:
            return s.hold()
        if self.seed & 1 == 0:
            self.seed >>= 1
            return s.release(DEVICE_A)
        self.seed = (self.seed >> 1) ^ 0xD008
        return s.release(DEVICE_B)

    def trace(self):
        return self.seed


class Worker:
    __slots__ = ("target", "letter")

    def __init__(self, letter):
        self.target = HANDLER_A
        self.letter = letter

    def run(self, s, p):
        if p is None:
            return s.suspend()
        self.target = HANDLER_B if self.target == HANDLER_A else HANDLER_A
        p.dest = self.target
        p.index = 0
        for i in range(4):
            self.letter += 1
            if self.letter > 26:
                self.letter = 1
            p.letters[i] = self.letter
        return s.send(p)

    def trace(self):
        return self.letter


class Handler:
    __slots__ = ("works", "datas")

    def __init__(self):
        self.works = None
        self.datas = None

    def run(self, s, p):
        if p is not None:
            if p.kind == WORK:
                self.works = p.append_to(self.works)
            else:
                self.datas = p.append_to(self.datas)
        work = self.works
        if work is not None:
            if work.index == 4:
                self.works = work.link
                return s.send(work)
            data = self.datas
            if data is not None:
                self.datas = data.link
                data.index = work.letters[work.index]
                work.index += 1
                return s.send(data)
        return s.suspend()

    def trace(self):
        return 0


class Device:
    __slots__ = ("held",)

    def __init__(self):
        self.held = None

    def run(self, s, p):
        if p is not None:
            self.held = p
            return s.hold()
        p = self.held
        if p is None:
            return s.suspend()
        self.held = None
        return s.send(p)

    def trace(self):
        return 0


def packets(n, dest, kind):
    queue = None
    for _ in range(n):
        queue = Packet(queue, dest, kind)
    return queue


def simulate(round):
    s = Scheduler()
    s.add(IDLE, None, Idle())
    s.add(WORKER, packets(2, WORKER, WORK), Worker(round % 26))
    s.add(HANDLER_A, packets(3, DEVICE_A, DATA), Handler())
    s.add(HANDLER_B, packets(3, DEVICE_B, DATA), Handler())
    s.add(DEVICE_A, None, Device())
    s.add(DEVICE_B, None, Device())
    s.schedule()
    return s


def main():
    queued = holds = check = 0
    for round in range(ROUNDS):
        s = simulate(round)
        queued += s.queued
        holds += s.holds
        check = (check * 31 + sum(t.task.trace() for t in s.blocks)) % 1000000007
    print(f"queued {queued}\nholds {holds}\ncheck {check}")


main()
