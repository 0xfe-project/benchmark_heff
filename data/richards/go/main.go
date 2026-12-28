package main

import "fmt"

const (
	rounds = 1000
	count  = 10000
	tasks  = 6
)

const (
	idleID = iota
	workerID
	handlerA
	handlerB
	deviceA
	deviceB
)

const (
	data = iota
	work
)

type packet struct {
	link    *packet
	dest    int
	kind    int
	index   int
	letters [4]int
}

func (p *packet) appendTo(queue *packet) *packet {
	p.link = nil
	if queue == nil {
		return p
	}
	last := queue
	for last.link != nil {
		last = last.link
	}
	last.link = p
	return queue
}

type task interface {
	run(s *scheduler, p *packet) *tcb
	trace() int
}

type tcb struct {
	link     *tcb
	id       int
	priority int
	held     bool
	waiting  bool
	pending  bool
	queue    *packet
	task     task
}

type scheduler struct {
	blocks  [tasks]*tcb
	list    *tcb
	current *tcb
	queued  int
	holds   int
}

func (s *scheduler) add(id int, queue *packet, t task) {
	s.list = &tcb{link: s.list, id: id, priority: id * 1000, waiting: id != idleID, pending: queue != nil, queue: queue, task: t}
	s.blocks[id] = s.list
}

func (s *scheduler) suspend() *tcb {
	s.current.waiting = true
	return s.current
}

func (s *scheduler) hold() *tcb {
	s.holds++
	s.current.held = true
	return s.current.link
}

func (s *scheduler) release(id int) *tcb {
	t := s.blocks[id]
	t.held = false
	if t.priority > s.current.priority {
		return t
	}
	return s.current
}

func (s *scheduler) send(p *packet) *tcb {
	t := s.blocks[p.dest]
	s.queued++
	p.dest = s.current.id
	first := t.queue == nil
	t.queue = p.appendTo(t.queue)
	if first {
		t.pending = true
		if t.priority > s.current.priority {
			return t
		}
	}
	return s.current
}

func (s *scheduler) schedule() {
	s.current = s.list
	for s.current != nil {
		t := s.current
		if t.held || (t.waiting && !t.pending) {
			s.current = t.link
			continue
		}
		var p *packet
		if t.waiting {
			p = t.queue
			t.queue = p.link
			t.waiting = false
			t.pending = t.queue != nil
		}
		s.current = t.task.run(s, p)
	}
}

type idle struct{ seed, count int }

func (t *idle) run(s *scheduler, _ *packet) *tcb {
	t.count--
	if t.count == 0 {
		return s.hold()
	}
	if t.seed&1 == 0 {
		t.seed >>= 1
		return s.release(deviceA)
	}
	t.seed = t.seed>>1 ^ 0xD008
	return s.release(deviceB)
}

func (t *idle) trace() int { return t.seed }

type worker struct{ target, letter int }

func (t *worker) run(s *scheduler, p *packet) *tcb {
	if p == nil {
		return s.suspend()
	}
	if t.target == handlerA {
		t.target = handlerB
	} else {
		t.target = handlerA
	}
	p.dest = t.target
	p.index = 0
	for i := range p.letters {
		t.letter++
		if t.letter > 26 {
			t.letter = 1
		}
		p.letters[i] = t.letter
	}
	return s.send(p)
}

func (t *worker) trace() int { return t.letter }

type handler struct{ works, datas *packet }

func (t *handler) run(s *scheduler, p *packet) *tcb {
	if p != nil {
		if p.kind == work {
			t.works = p.appendTo(t.works)
		} else {
			t.datas = p.appendTo(t.datas)
		}
	}
	if w := t.works; w != nil {
		if w.index == 4 {
			t.works = w.link
			return s.send(w)
		}
		if d := t.datas; d != nil {
			t.datas = d.link
			d.index = w.letters[w.index]
			w.index++
			return s.send(d)
		}
	}
	return s.suspend()
}

func (t *handler) trace() int { return 0 }

type device struct{ held *packet }

func (t *device) run(s *scheduler, p *packet) *tcb {
	if p != nil {
		t.held = p
		return s.hold()
	}
	p = t.held
	if p == nil {
		return s.suspend()
	}
	t.held = nil
	return s.send(p)
}

func (t *device) trace() int { return 0 }

func packets(n, dest, kind int) *packet {
	var queue *packet
	for range n {
		queue = &packet{link: queue, dest: dest, kind: kind}
	}
	return queue
}

func simulate(round int) (int, int, int) {
	s := &scheduler{}
	s.add(idleID, nil, &idle{1, count})
	s.add(workerID, packets(2, workerID, work), &worker{handlerA, round % 26})
	s.add(handlerA, packets(3, deviceA, data), &handler{})
	s.add(handlerB, packets(3, deviceB, data), &handler{})
	s.add(deviceA, nil, &device{})
	s.add(deviceB, nil, &device{})
	s.schedule()
	trace := 0
	for _, t := range s.blocks {
		trace += t.task.trace()
	}
	return s.queued, s.holds, trace
}

func main() {
	queued, holds, check := 0, 0, 0
	for round := range rounds {
		q, h, trace := simulate(round)
		queued += q
		holds += h
		check = (check*31 + trace) % 1000000007
	}
	fmt.Printf("queued %d\nholds %d\ncheck %d\n", queued, holds, check)
}
