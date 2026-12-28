#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

enum { ROUNDS = 1000, COUNT = 10000, TASKS = 6 };
enum { IDLE, WORKER, HANDLER_A, HANDLER_B, DEVICE_A, DEVICE_B };
enum { DATA, WORK };

typedef struct Packet {
    struct Packet *link;
    int dest, kind, index;
    int letters[4];
} Packet;

typedef struct Scheduler Scheduler;
typedef struct Tcb Tcb;
typedef struct Task Task;

struct Task {
    Tcb *(*run)(Task *, Scheduler *, Packet *);
    int64_t (*trace)(const Task *);
};

struct Tcb {
    Tcb *link;
    int id, priority;
    bool held, waiting, pending;
    Packet *queue;
    Task *task;
};

struct Scheduler {
    Tcb *blocks[TASKS];
    Tcb *list, *current;
    int64_t queued, holds;
};

static void *allocate(size_t size) {
    void *p = malloc(size);
    if (!p) abort();
    return p;
}

static Packet *packet(Packet *link, int dest, int kind) {
    Packet *p = allocate(sizeof *p);
    *p = (Packet){ link, dest, kind, 0, { 0 } };
    return p;
}

static void release_packets(Packet *p) {
    while (p) {
        Packet *next = p->link;
        free(p);
        p = next;
    }
}

static Packet *append(Packet *queue, Packet *p) {
    p->link = NULL;
    if (!queue) return p;
    Packet *last = queue;
    while (last->link) last = last->link;
    last->link = p;
    return queue;
}

static Tcb *suspend(Scheduler *s) {
    s->current->waiting = true;
    return s->current;
}

static Tcb *hold(Scheduler *s) {
    s->holds++;
    s->current->held = true;
    return s->current->link;
}

static Tcb *release(Scheduler *s, int id) {
    Tcb *t = s->blocks[id];
    t->held = false;
    return t->priority > s->current->priority ? t : s->current;
}

static Tcb *send(Scheduler *s, Packet *p) {
    Tcb *t = s->blocks[p->dest];
    s->queued++;
    p->dest = s->current->id;
    bool first = !t->queue;
    t->queue = append(t->queue, p);
    if (first) {
        t->pending = true;
        if (t->priority > s->current->priority) return t;
    }
    return s->current;
}

static int64_t no_trace(const Task *t) {
    (void)t;
    return 0;
}

typedef struct { Task base; int seed, count; } Idle;

static Tcb *run_idle(Task *task, Scheduler *s, Packet *p) {
    (void)p;
    Idle *t = (Idle *)task;
    if (--t->count == 0) return hold(s);
    if (t->seed & 1) {
        t->seed = (t->seed >> 1) ^ 0xD008;
        return release(s, DEVICE_B);
    }
    t->seed >>= 1;
    return release(s, DEVICE_A);
}

static int64_t trace_idle(const Task *t) { return ((const Idle *)t)->seed; }

typedef struct { Task base; int target, letter; } Worker;

static Tcb *run_worker(Task *task, Scheduler *s, Packet *p) {
    Worker *t = (Worker *)task;
    if (!p) return suspend(s);
    t->target = t->target == HANDLER_A ? HANDLER_B : HANDLER_A;
    p->dest = t->target;
    p->index = 0;
    for (int i = 0; i < 4; i++) {
        if (++t->letter > 26) t->letter = 1;
        p->letters[i] = t->letter;
    }
    return send(s, p);
}

static int64_t trace_worker(const Task *t) { return ((const Worker *)t)->letter; }

typedef struct { Task base; Packet *works, *datas; } Handler;

static Tcb *run_handler(Task *task, Scheduler *s, Packet *p) {
    Handler *t = (Handler *)task;
    if (p) {
        if (p->kind == WORK) t->works = append(t->works, p);
        else t->datas = append(t->datas, p);
    }
    Packet *work = t->works;
    if (work) {
        if (work->index == 4) {
            t->works = work->link;
            return send(s, work);
        }
        Packet *data = t->datas;
        if (data) {
            t->datas = data->link;
            data->index = work->letters[work->index++];
            return send(s, data);
        }
    }
    return suspend(s);
}

typedef struct { Task base; Packet *held; } Device;

static Tcb *run_device(Task *task, Scheduler *s, Packet *p) {
    Device *t = (Device *)task;
    if (p) {
        t->held = p;
        return hold(s);
    }
    p = t->held;
    if (!p) return suspend(s);
    t->held = NULL;
    return send(s, p);
}

static void add(Scheduler *s, int id, Packet *queue, Task *task) {
    Tcb *t = allocate(sizeof *t);
    *t = (Tcb){ s->list, id, id * 1000, false, id != IDLE, queue != NULL, queue, task };
    s->blocks[id] = s->list = t;
}

static Packet *packets(int n, int dest, int kind) {
    Packet *queue = NULL;
    while (n--) queue = packet(queue, dest, kind);
    return queue;
}

static Task *handler(void) {
    Handler *t = allocate(sizeof *t);
    *t = (Handler){ { run_handler, no_trace }, NULL, NULL };
    return &t->base;
}

static Task *device(void) {
    Device *t = allocate(sizeof *t);
    *t = (Device){ { run_device, no_trace }, NULL };
    return &t->base;
}

static void schedule(Scheduler *s) {
    s->current = s->list;
    while (s->current) {
        Tcb *t = s->current;
        if (t->held || (t->waiting && !t->pending)) {
            s->current = t->link;
            continue;
        }
        Packet *p = NULL;
        if (t->waiting) {
            p = t->queue;
            t->queue = p->link;
            t->waiting = false;
            t->pending = t->queue != NULL;
        }
        s->current = t->task->run(t->task, s, p);
    }
}

static void destroy(Scheduler *s) {
    for (int i = 0; i < TASKS; i++) {
        Tcb *t = s->blocks[i];
        release_packets(t->queue);
        if (t->task->run == run_handler) {
            release_packets(((Handler *)t->task)->works);
            release_packets(((Handler *)t->task)->datas);
        } else if (t->task->run == run_device) {
            free(((Device *)t->task)->held);
        }
        free(t->task);
        free(t);
    }
}

int main(void) {
    int64_t queued = 0, holds = 0, check = 0;
    for (int round = 0; round < ROUNDS; round++) {
        Scheduler s = { 0 };
        Idle *idle = allocate(sizeof *idle);
        *idle = (Idle){ { run_idle, trace_idle }, 1, COUNT };
        Worker *worker = allocate(sizeof *worker);
        *worker = (Worker){ { run_worker, trace_worker }, HANDLER_A, round % 26 };
        add(&s, IDLE, NULL, &idle->base);
        add(&s, WORKER, packets(2, WORKER, WORK), &worker->base);
        add(&s, HANDLER_A, packets(3, DEVICE_A, DATA), handler());
        add(&s, HANDLER_B, packets(3, DEVICE_B, DATA), handler());
        add(&s, DEVICE_A, NULL, device());
        add(&s, DEVICE_B, NULL, device());
        schedule(&s);
        int64_t trace = 0;
        for (int i = 0; i < TASKS; i++) trace += s.blocks[i]->task->trace(s.blocks[i]->task);
        queued += s.queued;
        holds += s.holds;
        check = (check * 31 + trace) % 1000000007;
        destroy(&s);
    }
    printf("queued %lld\nholds %lld\ncheck %lld\n", (long long)queued, (long long)holds, (long long)check);
}
