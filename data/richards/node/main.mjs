const ROUNDS = 1000, COUNT = 10000;
const IDLE = 0, WORKER = 1, HANDLER_A = 2, HANDLER_B = 3, DEVICE_A = 4, DEVICE_B = 5;
const DATA = 0, WORK = 1;

class Packet {
  constructor(link, dest, kind) {
    this.link = link;
    this.dest = dest;
    this.kind = kind;
    this.index = 0;
    this.letters = [0, 0, 0, 0];
  }
  appendTo(queue) {
    this.link = null;
    if (queue === null) return this;
    let last = queue;
    while (last.link !== null) last = last.link;
    last.link = this;
    return queue;
  }
}

class Tcb {
  constructor(link, id, queue, task) {
    this.link = link;
    this.id = id;
    this.priority = id * 1000;
    this.held = false;
    this.waiting = id !== IDLE;
    this.pending = queue !== null;
    this.queue = queue;
    this.task = task;
  }
}

class Scheduler {
  constructor() {
    this.blocks = [];
    this.list = null;
    this.current = null;
    this.queued = 0;
    this.holds = 0;
  }
  add(id, queue, task) {
    this.list = new Tcb(this.list, id, queue, task);
    this.blocks.push(this.list);
  }
  suspend() {
    this.current.waiting = true;
    return this.current;
  }
  hold() {
    this.holds++;
    this.current.held = true;
    return this.current.link;
  }
  release(id) {
    const t = this.blocks[id];
    t.held = false;
    return t.priority > this.current.priority ? t : this.current;
  }
  send(p) {
    const t = this.blocks[p.dest];
    this.queued++;
    p.dest = this.current.id;
    const first = t.queue === null;
    t.queue = p.appendTo(t.queue);
    if (first) {
      t.pending = true;
      if (t.priority > this.current.priority) return t;
    }
    return this.current;
  }
  schedule() {
    this.current = this.list;
    while (this.current !== null) {
      const t = this.current;
      if (t.held || (t.waiting && !t.pending)) {
        this.current = t.link;
        continue;
      }
      let p = null;
      if (t.waiting) {
        p = t.queue;
        t.queue = p.link;
        t.waiting = false;
        t.pending = t.queue !== null;
      }
      this.current = t.task.run(this, p);
    }
  }
}

class Idle {
  constructor() {
    this.seed = 1;
    this.count = COUNT;
  }
  run(s, _) {
    if (--this.count === 0) return s.hold();
    if ((this.seed & 1) === 0) {
      this.seed >>= 1;
      return s.release(DEVICE_A);
    }
    this.seed = (this.seed >> 1) ^ 0xD008;
    return s.release(DEVICE_B);
  }
  trace() { return this.seed; }
}

class Worker {
  constructor(letter) {
    this.target = HANDLER_A;
    this.letter = letter;
  }
  run(s, p) {
    if (p === null) return s.suspend();
    this.target = this.target === HANDLER_A ? HANDLER_B : HANDLER_A;
    p.dest = this.target;
    p.index = 0;
    for (let i = 0; i < 4; i++) {
      if (++this.letter > 26) this.letter = 1;
      p.letters[i] = this.letter;
    }
    return s.send(p);
  }
  trace() { return this.letter; }
}

class Handler {
  constructor() {
    this.works = null;
    this.datas = null;
  }
  run(s, p) {
    if (p !== null) {
      if (p.kind === WORK) this.works = p.appendTo(this.works);
      else this.datas = p.appendTo(this.datas);
    }
    const work = this.works;
    if (work !== null) {
      if (work.index === 4) {
        this.works = work.link;
        return s.send(work);
      }
      const data = this.datas;
      if (data !== null) {
        this.datas = data.link;
        data.index = work.letters[work.index++];
        return s.send(data);
      }
    }
    return s.suspend();
  }
  trace() { return 0; }
}

class Device {
  constructor() { this.held = null; }
  run(s, p) {
    if (p !== null) {
      this.held = p;
      return s.hold();
    }
    const kept = this.held;
    if (kept === null) return s.suspend();
    this.held = null;
    return s.send(kept);
  }
  trace() { return 0; }
}

function packets(n, dest, kind) {
  let queue = null;
  for (let i = 0; i < n; i++) queue = new Packet(queue, dest, kind);
  return queue;
}

function simulate(round) {
  const s = new Scheduler();
  s.add(IDLE, null, new Idle());
  s.add(WORKER, packets(2, WORKER, WORK), new Worker(round % 26));
  s.add(HANDLER_A, packets(3, DEVICE_A, DATA), new Handler());
  s.add(HANDLER_B, packets(3, DEVICE_B, DATA), new Handler());
  s.add(DEVICE_A, null, new Device());
  s.add(DEVICE_B, null, new Device());
  s.schedule();
  return s;
}

let queued = 0, holds = 0, check = 0;
for (let round = 0; round < ROUNDS; round++) {
  const s = simulate(round);
  let trace = 0;
  for (const t of s.blocks) trace += t.task.trace();
  queued += s.queued;
  holds += s.holds;
  check = (check * 31 + trace) % 1000000007;
}
console.log(`queued ${queued}\nholds ${holds}\ncheck ${check}`);
