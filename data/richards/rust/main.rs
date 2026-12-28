const ROUNDS: usize = 1000;
const COUNT: i64 = 10000;

const IDLE: usize = 0;
const WORKER: usize = 1;
const HANDLER_A: usize = 2;
const HANDLER_B: usize = 3;
const DEVICE_A: usize = 4;
const DEVICE_B: usize = 5;

#[derive(Clone, Copy, PartialEq)]
enum Kind {
    Data,
    Work,
}

type Queue = Option<Box<Packet>>;

struct Packet {
    link: Queue,
    dest: usize,
    kind: Kind,
    index: usize,
    letters: [usize; 4],
}

fn append(queue: &mut Queue, packet: Box<Packet>) {
    let mut end = queue;
    while let Some(p) = end {
        end = &mut p.link;
    }
    *end = Some(packet);
}

fn pop(queue: &mut Queue) -> Queue {
    let mut packet = queue.take()?;
    *queue = packet.link.take();
    Some(packet)
}

struct Tcb {
    link: Option<usize>,
    priority: usize,
    held: bool,
    waiting: bool,
    pending: bool,
    queue: Queue,
}

trait Task {
    fn run(&mut self, s: &mut Scheduler, packet: Queue) -> Option<usize>;
    fn trace(&self) -> usize {
        0
    }
}

struct Scheduler {
    blocks: Vec<Tcb>,
    current: usize,
    queued: usize,
    holds: usize,
}

impl Scheduler {
    fn suspend(&mut self) -> Option<usize> {
        self.blocks[self.current].waiting = true;
        Some(self.current)
    }

    fn hold(&mut self) -> Option<usize> {
        self.holds += 1;
        let t = &mut self.blocks[self.current];
        t.held = true;
        t.link
    }

    fn higher(&self, id: usize) -> Option<usize> {
        if self.blocks[id].priority > self.blocks[self.current].priority { Some(id) } else { Some(self.current) }
    }

    fn release(&mut self, id: usize) -> Option<usize> {
        self.blocks[id].held = false;
        self.higher(id)
    }

    fn send(&mut self, mut packet: Box<Packet>) -> Option<usize> {
        let id = packet.dest;
        self.queued += 1;
        packet.dest = self.current;
        let t = &mut self.blocks[id];
        let first = t.queue.is_none();
        append(&mut t.queue, packet);
        if first {
            t.pending = true;
            self.higher(id)
        } else {
            Some(self.current)
        }
    }
}

struct Idle {
    seed: usize,
    count: i64,
}

impl Task for Idle {
    fn run(&mut self, s: &mut Scheduler, _: Queue) -> Option<usize> {
        self.count -= 1;
        if self.count == 0 {
            s.hold()
        } else if self.seed & 1 == 0 {
            self.seed >>= 1;
            s.release(DEVICE_A)
        } else {
            self.seed = (self.seed >> 1) ^ 0xD008;
            s.release(DEVICE_B)
        }
    }

    fn trace(&self) -> usize {
        self.seed
    }
}

struct Worker {
    target: usize,
    letter: usize,
}

impl Task for Worker {
    fn run(&mut self, s: &mut Scheduler, packet: Queue) -> Option<usize> {
        let Some(mut p) = packet else { return s.suspend() };
        self.target = if self.target == HANDLER_A { HANDLER_B } else { HANDLER_A };
        p.dest = self.target;
        p.index = 0;
        for slot in &mut p.letters {
            self.letter += 1;
            if self.letter > 26 {
                self.letter = 1;
            }
            *slot = self.letter;
        }
        s.send(p)
    }

    fn trace(&self) -> usize {
        self.letter
    }
}

#[derive(Default)]
struct Handler {
    works: Queue,
    datas: Queue,
}

impl Task for Handler {
    fn run(&mut self, s: &mut Scheduler, packet: Queue) -> Option<usize> {
        if let Some(p) = packet {
            append(if p.kind == Kind::Work { &mut self.works } else { &mut self.datas }, p);
        }
        if let Some(work) = &mut self.works {
            if work.index == 4 {
                let work = pop(&mut self.works).unwrap();
                return s.send(work);
            }
            if let Some(mut data) = pop(&mut self.datas) {
                data.index = work.letters[work.index];
                work.index += 1;
                return s.send(data);
            }
        }
        s.suspend()
    }
}

#[derive(Default)]
struct Device {
    held: Queue,
}

impl Task for Device {
    fn run(&mut self, s: &mut Scheduler, packet: Queue) -> Option<usize> {
        if packet.is_some() {
            self.held = packet;
            return s.hold();
        }
        match self.held.take() {
            Some(p) => s.send(p),
            None => s.suspend(),
        }
    }
}

fn packets(n: usize, dest: usize, kind: Kind) -> Queue {
    (0..n).fold(None, |link, _| Some(Box::new(Packet { link, dest, kind, index: 0, letters: [0; 4] })))
}

fn schedule(s: &mut Scheduler, tasks: &mut [Box<dyn Task>]) {
    let mut next = Some(tasks.len() - 1);
    while let Some(id) = next {
        s.current = id;
        let t = &mut s.blocks[id];
        if t.held || (t.waiting && !t.pending) {
            next = t.link;
            continue;
        }
        let mut packet = None;
        if t.waiting {
            packet = pop(&mut t.queue);
            t.waiting = false;
            t.pending = t.queue.is_some();
        }
        next = tasks[id].run(s, packet);
    }
}

fn simulate(round: usize) -> (usize, usize, usize) {
    let mut tasks: Vec<Box<dyn Task>> = vec![
        Box::new(Idle { seed: 1, count: COUNT }),
        Box::new(Worker { target: HANDLER_A, letter: round % 26 }),
        Box::new(Handler::default()),
        Box::new(Handler::default()),
        Box::new(Device::default()),
        Box::new(Device::default()),
    ];
    let queues = [
        None,
        packets(2, WORKER, Kind::Work),
        packets(3, DEVICE_A, Kind::Data),
        packets(3, DEVICE_B, Kind::Data),
        None,
        None,
    ];
    let blocks = queues
        .into_iter()
        .enumerate()
        .map(|(id, queue)| Tcb {
            link: id.checked_sub(1),
            priority: id * 1000,
            held: false,
            waiting: id != IDLE,
            pending: queue.is_some(),
            queue,
        })
        .collect();
    let mut s = Scheduler { blocks, current: 0, queued: 0, holds: 0 };
    schedule(&mut s, &mut tasks);
    (s.queued, s.holds, tasks.iter().map(|t| t.trace()).sum())
}

fn main() {
    let (mut queued, mut holds, mut check) = (0, 0, 0);
    for round in 0..ROUNDS {
        let (q, h, trace) = simulate(round);
        queued += q;
        holds += h;
        check = (check * 31 + trace) % 1000000007;
    }
    println!("queued {queued}\nholds {holds}\ncheck {check}");
}
