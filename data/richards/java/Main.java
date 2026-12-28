public final class Main {
    static final int ROUNDS = 1000, COUNT = 10000;
    static final int IDLE = 0, WORKER = 1, HANDLER_A = 2, HANDLER_B = 3, DEVICE_A = 4, DEVICE_B = 5;

    enum Kind { DATA, WORK }

    static final class Packet {
        Packet link;
        int dest;
        final Kind kind;
        int index;
        final int[] letters = new int[4];

        Packet(Packet link, int dest, Kind kind) {
            this.link = link;
            this.dest = dest;
            this.kind = kind;
        }

        Packet appendTo(Packet queue) {
            link = null;
            if (queue == null) return this;
            Packet last = queue;
            while (last.link != null) last = last.link;
            last.link = this;
            return queue;
        }
    }

    interface Task {
        Tcb run(Scheduler s, Packet p);

        default long trace() { return 0; }
    }

    static final class Tcb {
        final Tcb link;
        final int id, priority;
        boolean held, waiting, pending;
        Packet queue;
        final Task task;

        Tcb(Tcb link, int id, Packet queue, Task task) {
            this.link = link;
            this.id = id;
            this.priority = id * 1000;
            this.waiting = id != IDLE;
            this.pending = queue != null;
            this.queue = queue;
            this.task = task;
        }
    }

    static final class Scheduler {
        final Tcb[] blocks = new Tcb[6];
        Tcb list, current;
        long queued, holds;

        void add(int id, Packet queue, Task task) {
            list = new Tcb(list, id, queue, task);
            blocks[id] = list;
        }

        Tcb suspend() {
            current.waiting = true;
            return current;
        }

        Tcb hold() {
            holds++;
            current.held = true;
            return current.link;
        }

        Tcb release(int id) {
            Tcb t = blocks[id];
            t.held = false;
            return t.priority > current.priority ? t : current;
        }

        Tcb send(Packet p) {
            Tcb t = blocks[p.dest];
            queued++;
            p.dest = current.id;
            boolean first = t.queue == null;
            t.queue = p.appendTo(t.queue);
            if (first) {
                t.pending = true;
                if (t.priority > current.priority) return t;
            }
            return current;
        }

        void schedule() {
            current = list;
            while (current != null) {
                Tcb t = current;
                if (t.held || (t.waiting && !t.pending)) {
                    current = t.link;
                    continue;
                }
                Packet p = null;
                if (t.waiting) {
                    p = t.queue;
                    t.queue = p.link;
                    t.waiting = false;
                    t.pending = t.queue != null;
                }
                current = t.task.run(this, p);
            }
        }
    }

    static final class Idle implements Task {
        int seed = 1, count = COUNT;

        public Tcb run(Scheduler s, Packet p) {
            if (--count == 0) return s.hold();
            if ((seed & 1) == 0) {
                seed >>= 1;
                return s.release(DEVICE_A);
            }
            seed = (seed >> 1) ^ 0xD008;
            return s.release(DEVICE_B);
        }

        public long trace() { return seed; }
    }

    static final class Worker implements Task {
        int target = HANDLER_A, letter;

        Worker(int letter) { this.letter = letter; }

        public Tcb run(Scheduler s, Packet p) {
            if (p == null) return s.suspend();
            target = target == HANDLER_A ? HANDLER_B : HANDLER_A;
            p.dest = target;
            p.index = 0;
            for (int i = 0; i < 4; i++) {
                if (++letter > 26) letter = 1;
                p.letters[i] = letter;
            }
            return s.send(p);
        }

        public long trace() { return letter; }
    }

    static final class Handler implements Task {
        Packet works, datas;

        public Tcb run(Scheduler s, Packet p) {
            if (p != null) {
                if (p.kind == Kind.WORK) works = p.appendTo(works);
                else datas = p.appendTo(datas);
            }
            Packet work = works;
            if (work != null) {
                if (work.index == 4) {
                    works = work.link;
                    return s.send(work);
                }
                Packet data = datas;
                if (data != null) {
                    datas = data.link;
                    data.index = work.letters[work.index++];
                    return s.send(data);
                }
            }
            return s.suspend();
        }
    }

    static final class Device implements Task {
        Packet held;

        public Tcb run(Scheduler s, Packet p) {
            if (p != null) {
                held = p;
                return s.hold();
            }
            p = held;
            if (p == null) return s.suspend();
            held = null;
            return s.send(p);
        }
    }

    static Packet packets(int n, int dest, Kind kind) {
        Packet queue = null;
        for (int i = 0; i < n; i++) queue = new Packet(queue, dest, kind);
        return queue;
    }

    static Scheduler simulate(int round) {
        Scheduler s = new Scheduler();
        s.add(IDLE, null, new Idle());
        s.add(WORKER, packets(2, WORKER, Kind.WORK), new Worker(round % 26));
        s.add(HANDLER_A, packets(3, DEVICE_A, Kind.DATA), new Handler());
        s.add(HANDLER_B, packets(3, DEVICE_B, Kind.DATA), new Handler());
        s.add(DEVICE_A, null, new Device());
        s.add(DEVICE_B, null, new Device());
        s.schedule();
        return s;
    }

    public static void main(String[] args) {
        long queued = 0, holds = 0, check = 0;
        for (int round = 0; round < ROUNDS; round++) {
            Scheduler s = simulate(round);
            long trace = 0;
            for (Tcb t : s.blocks) trace += t.task.trace();
            queued += s.queued;
            holds += s.holds;
            check = (check * 31 + trace) % 1000000007;
        }
        System.out.println("queued " + queued + "\nholds " + holds + "\ncheck " + check);
    }
}
