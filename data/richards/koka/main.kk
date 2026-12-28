module main

import std/num/int32

val rounds = 1000
val count = 10000
val worker-id = 1
val handler-a = 2
val handler-b = 3
val device-a = 4
val device-b = 5

type kind
  Data
  Work

struct packet
  dest : int
  kind : kind
  index : int
  w0 : int
  w1 : int
  w2 : int
  w3 : int

type task
  Idle(seed : int32, left : int)
  Worker(target : int, letter : int)
  Handler(works : list<packet>, datas : list<packet>)
  Device(kept : maybe<packet>)

type action
  Suspend(task : task)
  Hold(task : task)
  Release(id : int, task : task)
  Send(packet : packet, task : task)

struct tcb
  priority : int
  held : bool
  waiting : bool
  queue : list<packet>
  task : task

fun enqueue(queue : list<packet>, p : packet) : list<packet>
  match queue
    Nil -> [p]
    Cons(q, qs) -> Cons(q, enqueue(qs, p))

fun next-letter(l : int) : int
  if l >= 26 then 1 else l + 1

fun pick(i : int, p : packet) : int
  match i
    0 -> p.w0
    1 -> p.w1
    2 -> p.w2
    _ -> p.w3

fun relay(works : list<packet>, datas : list<packet>) : action
  match works
    Nil -> Suspend(Handler(Nil, datas))
    Cons(w, ws) ->
      if w.index == 4 then Send(w, Handler(ws, datas))
      else match datas
        Nil -> Suspend(Handler(Cons(w, ws), Nil))
        Cons(d, ds) ->
          val i = w.index
          val l = pick(i, w)
          Send(d(index = l), Handler(Cons(w(index = i + 1), ws), ds))

fun run(t : task, packet : maybe<packet>) : action
  match t
    Idle(seed, left) ->
      if left == 1 then Hold(Idle(seed, 0))
      elif seed.is-even then Release(device-a, Idle(seed.shr(1), left - 1))
      else Release(device-b, Idle(seed.shr(1).xor(0xD008.int32), left - 1))
    Worker(target, l0) -> match packet
      Nothing -> Suspend(Worker(target, l0))
      Just(Packet(_, k, _, _, _, _, _)) ->
        val to = if target == handler-a then handler-b else handler-a
        val l1 = next-letter(l0)
        val l2 = next-letter(l1)
        val l3 = next-letter(l2)
        val l4 = next-letter(l3)
        Send(Packet(to, k, 0, l1, l2, l3, l4), Worker(to, l4))
    Handler(works, datas) -> match packet
      Nothing -> relay(works, datas)
      Just(p) -> match p.kind
        Work -> relay(enqueue(works, p), datas)
        Data -> relay(works, enqueue(datas, p))
    Device(kept) -> match packet
      Just(p) -> Hold(Device(Just(p)))
      Nothing -> match kept
        Nothing -> Suspend(Device(Nothing))
        Just(p) -> Send(p, Device(Nothing))

fun packets(n : int, dest : int, kind : kind) : list<packet>
  list(1, n).map fn(_) Packet(dest, kind, 0, 0, 0, 0, 0)

fun start(round : int) : vector<tcb>
  [ Tcb(0, False, False, [], Idle(1.int32, count)),
    Tcb(1000, False, True, packets(2, worker-id, Work), Worker(handler-a, round % 26)),
    Tcb(2000, False, True, packets(3, device-a, Data), Handler([], [])),
    Tcb(3000, False, True, packets(3, device-b, Data), Handler([], [])),
    Tcb(4000, False, True, [], Device(Nothing)),
    Tcb(5000, False, True, [], Device(Nothing)) ].vector

fun trace(t : task) : int
  match t
    Idle(seed, _) -> seed.int
    Worker(_, l) -> l
    _ -> 0

fun simulate(round : int) : <div,exn> (int, int, int)
  val resting = Tcb(0, False, True, [], Device(Nothing))
  var blocks := start(round)
  var current := device-b
  var queued := 0
  var holds := 0
  while { current >= 0 }
    val i = current
    val t = blocks[i]
    if t.held || (t.waiting && t.queue.is-nil) then current := i - 1
    else
      blocks[i] := resting
      match t
        Tcb(pri, _, w, q, k0) ->
          val (packet, rest) = match q
            Cons(p, ps) | w -> (Just(p), ps)
            _ -> (Nothing, q)
          match run(k0, packet)
            Suspend(k) -> blocks[i] := Tcb(pri, False, True, rest, k)
            Hold(k) ->
              holds := holds + 1
              blocks[i] := Tcb(pri, True, False, rest, k)
              current := i - 1
            Release(o, k) ->
              blocks[i] := Tcb(pri, False, False, rest, k)
              val other = blocks[o]
              if other.priority > pri then current := o
              blocks[o] := other(held = False)
            Send(p, k) ->
              queued := queued + 1
              blocks[i] := Tcb(pri, False, False, rest, k)
              val o = p.dest
              val other = blocks[o]
              blocks[o] := resting
              if other.queue.is-nil && other.priority > pri then current := o
              match other
                Tcb(opri, oheld, owaiting, oqueue, otask) ->
                  blocks[o] := Tcb(opri, oheld, owaiting, enqueue(oqueue, p(dest = i)), otask)
  (queued, holds, blocks.list.map(fn(t) t.task.trace).sum)

pub fun main()
  var queued := 0
  var holds := 0
  var check := 0
  for(0, rounds - 1) fn(round)
    val (q, h, t) = simulate(round)
    queued := queued + q
    holds := holds + h
    check := (check * 31 + t) % 1000000007
  println("queued " ++ queued.show)
  println("holds " ++ holds.show)
  println("check " ++ check.show)
