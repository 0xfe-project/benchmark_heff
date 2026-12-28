module main

val size = 1000
val rounds = 1000
val modulus = 1000003

val required = 0
val preferred = 2
val strong-default = 3
val normal = 4
val weakest = 6

type direction
  Unsatisfied
  Forward
  Backward

alias cell<a> = ref<global,a>
alias world = <st<global>,div,exn>

div type variable
  Variable(value : cell<int>, constraints : cell<list<constr>>, determined-by : cell<maybe<constr>>, mark : cell<int>, walk : cell<int>, stay : cell<bool>)

type constr
  Constr(number : int, kind : kind, strength : int, direction : cell<direction>)

type kind
  Stay(v : variable)
  Edit(v : variable)
  Equality(first : variable, second : variable)
  Scale(source : variable, target : variable, scale : variable, offset : variable)

struct planner
  last-mark : cell<int>
  last-number : cell<int>

fun new-variable(value : int) : world variable
  Variable(ref(value), ref([]), ref(Nothing), ref(0), ref(weakest), ref(True))

fun new-planner() : world planner
  Planner(ref(0), ref(0))

fun next(counter : cell<int>) : world int
  val n = !counter + 1
  counter := n
  n

fun is-satisfied(c : constr) : world bool
  match !c.direction
    Unsatisfied -> False
    _ -> True

fun runs-forward(c : constr) : world bool
  match !c.direction
    Forward -> True
    _ -> False

fun mark-unsatisfied(c : constr) : world ()
  c.direction.set(Unsatisfied)

fun input-of(c : constr, a : variable, b : variable) : world variable
  if c.runs-forward then a else b

fun output(c : constr) : world variable
  match c.kind
    Stay(v) -> v
    Edit(v) -> v
    Equality(a, b) -> c.input-of(b, a)
    Scale(a, b) -> c.input-of(b, a)

fun variables-of(c : constr) : list<variable>
  match c.kind
    Stay(v) -> [v]
    Edit(v) -> [v]
    Equality(a, b) -> [a, b]
    Scale(a, b, s, o) -> [a, b, s, o]

fun connect(c : constr) : world ()
  c.variables-of.foreach fn(v)
    v.constraints.set(Cons(c, !v.constraints))

fun without(cs : list<constr>, removed : int) : list<constr>
  match cs
    Nil -> Nil
    Cons(c, rest) -> if c.number == removed then rest else Cons(c, rest.without(removed))

fun disconnect(c : constr) : world ()
  c.variables-of.foreach fn(v)
    v.constraints.set((!v.constraints).without(c.number))
  c.mark-unsatisfied

fun towards(wanted : direction, strength : int, target : variable) : world direction
  if strength < !target.walk then wanted else Unsatisfied

fun choose-unary(v : variable, strength : int, now : int) : world direction
  if !v.mark == now then Unsatisfied else towards(Forward, strength, v)

fun choose-binary(a : variable, b : variable, strength : int, now : int) : world direction
  val b-marked = !b.mark == now
  if !a.mark == now then
    if b-marked then Unsatisfied else towards(Forward, strength, b)
  elif b-marked || !b.walk < !a.walk then towards(Backward, strength, a)
  else towards(Forward, strength, b)

fun choose-method(c : constr, now : int) : world ()
  val chosen = match c.kind
    Stay(v) -> choose-unary(v, c.strength, now)
    Edit(v) -> choose-unary(v, c.strength, now)
    Equality(a, b) -> choose-binary(a, b, c.strength, now)
    Scale(a, b) -> choose-binary(a, b, c.strength, now)
  c.direction.set(chosen)

fun mark-inputs(c : constr, now : int) : world ()
  match c.kind
    Stay -> ()
    Edit -> ()
    Equality(a, b) -> c.input-of(a, b).mark.set(now)
    Scale(a, b, s, o) ->
      c.input-of(a, b).mark.set(now)
      s.mark.set(now)
      o.mark.set(now)

fun is-known(input : variable, now : int) : world bool
  !input.mark == now || !input.stay || (!input.determined-by).is-nothing

fun inputs-known(c : constr, now : int) : world bool
  match c.kind
    Stay -> True
    Edit -> True
    Equality(a, b) -> c.input-of(a, b).is-known(now)
    Scale(a, b) -> c.input-of(a, b).is-known(now)

fun execute(c : constr) : world ()
  match c.kind
    Stay -> ()
    Edit -> ()
    Equality(a, b) ->
      if c.runs-forward then b.value.set(!a.value)
      else a.value.set(!b.value)
    Scale(a, b, s, o) ->
      if c.runs-forward then b.value.set(!a.value * !s.value + !o.value)
      else a.value.set((!b.value - !o.value) / !s.value)

fun settle(c : constr, out : variable, new-walk : int, new-stay : bool) : world ()
  out.walk.set(new-walk)
  out.stay.set(new-stay)
  if new-stay then c.execute

fun recalculate(c : constr) : world ()
  match c.kind
    Stay(v) -> c.settle(v, c.strength, True)
    Edit(v) -> c.settle(v, c.strength, False)
    Equality(a, b) ->
      val input = c.input-of(a, b)
      c.settle(c.input-of(b, a), max(c.strength, !input.walk), !input.stay)
    Scale(a, b, s, o) ->
      val input = c.input-of(a, b)
      c.settle(c.input-of(b, a), max(c.strength, !input.walk), !input.stay && !s.stay && !o.stay)

fun consumers(cs : list<constr>, determining : int, todo : list<constr>) : world list<constr>
  match cs
    Nil -> todo
    Cons(c, rest) ->
      if c.number != determining && c.is-satisfied then consumers(rest, determining, Cons(c, todo))
      else consumers(rest, determining, todo)

fun with-consumers(v : variable, todo : list<constr>) : world list<constr>
  val determining = match !v.determined-by
    Just(d) -> d.number
    Nothing -> 0
  consumers(!v.constraints, determining, todo)

fun add-propagate(todo : list<constr>, now : int) : world ()
  match todo
    Nil -> ()
    Cons(c, rest) ->
      val out = c.output
      if !out.mark == now then throw("cycle encountered")
      c.recalculate
      add-propagate(out.with-consumers(rest), now)

fun satisfy(c : constr, now : int) : world maybe<constr>
  c.choose-method(now)
  if c.is-satisfied then
    c.mark-inputs(now)
    val out = c.output
    val overridden = !out.determined-by
    match overridden
      Just(d) -> d.mark-unsatisfied
      Nothing -> ()
    out.determined-by.set(Just(c))
    add-propagate([c], now)
    out.mark.set(now)
    overridden
  elif c.strength == required then throw("could not satisfy a required constraint")
  else Nothing

fun satisfy-all(c : constr, now : int) : world ()
  match c.satisfy(now)
    Just(d) -> satisfy-all(d, now)
    Nothing -> ()

fun incremental-add(p : planner, c : constr) : world ()
  satisfy-all(c, p.last-mark.next)

fun unsatisfied-of(cs : list<constr>, acc : list<constr>) : world list<constr>
  match cs
    Nil -> acc
    Cons(c, rest) -> unsatisfied-of(rest, if c.is-satisfied then acc else Cons(c, acc))

fun remove-propagate(v : variable, unsatisfied : list<constr>, todo : list<constr>) : world list<constr>
  val unsatisfied1 = unsatisfied-of(!v.constraints, unsatisfied)
  match v.with-consumers(todo)
    Nil -> unsatisfied1
    Cons(c, rest) ->
      c.recalculate
      remove-propagate(c.output, unsatisfied1, rest)

fun remove-propagate-from(out : variable) : world list<constr>
  out.determined-by.set(Nothing)
  out.walk.set(weakest)
  out.stay.set(True)
  remove-propagate(out, [], [])

fun add(p : planner, kind : kind, strength : int) : world constr
  val c = Constr(p.last-number.next, kind, strength, ref(Unsatisfied))
  c.connect
  p.incremental-add(c)
  c

fun destroy(p : planner, c : constr) : world ()
  if c.is-satisfied then
    val out = c.output
    c.disconnect
    val unsatisfied = out.remove-propagate-from
    for(required, weakest - 1) fn(wanted)
      unsatisfied.foreach fn(d)
        if d.strength == wanted then p.incremental-add(d)
  else c.disconnect

fun plan-from(todo : list<constr>, now : int, plan : list<constr>) : world list<constr>
  match todo
    Nil -> plan.reverse
    Cons(c, rest) ->
      val out = c.output
      if !out.mark != now && c.inputs-known(now) then
        out.mark.set(now)
        plan-from(out.with-consumers(rest), now, Cons(c, plan))
      else plan-from(rest, now, plan)

fun extract-plan(p : planner, edit : constr) : world list<constr>
  val now = p.last-mark.next
  match edit.kind
    Edit -> if edit.is-satisfied then plan-from([edit], now, []) else []
    _ -> []

fun execute-plan(plan : list<constr>) : world ()
  match plan
    Nil -> ()
    Cons(c, rest) ->
      c.execute
      execute-plan(rest)

fun check(actual : int, expected : int) : world int
  if actual != expected then throw("expected " ++ expected.show ++ ", got " ++ actual.show)
  actual

fun mix(hash : int, value : int) : int
  (hash * 31 + value) % modulus

fun release(v : variable) : world ()
  v.constraints.set([])
  v.determined-by.set(Nothing)

fun link(p : planner, vs : list<variable>) : world ()
  match vs
    Cons(a, rest) -> match rest
      Cons(b) ->
        p.add(Equality(a, b), required)
        p.link(rest)
      Nil -> ()
    Nil -> ()

fun edits(i : int, stop : int, first : variable, end : variable, plan : list<constr>, hash : int) : world int
  if i == stop then hash
  else
    first.value.set(i)
    plan.execute-plan
    edits(i + 1, stop, first, end, plan, mix(hash, check(!end.value, i)))

fun chain-test(n : int, round : int, start : int) : world int
  val p = new-planner()
  val first = new-variable(0)
  val variables = Cons(first, list(1, n, fn(_) new-variable(0)))
  p.link(variables)
  val end = variables.last.default(first)
  p.add(Stay(end), strong-default)
  val edit = p.add(Edit(first), preferred)
  val plan = p.extract-plan(edit)
  val hash = edits(round, round + 100, first, end, plan, start)
  p.destroy(edit)
  variables.foreach(release)
  hash

fun change(p : planner, v : variable, new-value : int) : world ()
  val edit = p.add(Edit(v), preferred)
  val plan = p.extract-plan(edit)
  repeat(10)
    v.value.set(new-value)
    plan.execute-plan
  p.destroy(edit)

fun check-all(pairs : list<(variable, variable)>, scale : int, offset : int, hash : int) : world int
  match pairs
    Nil -> hash
    Cons((source, target), rest) ->
      val shown = check(!target.value, !source.value * scale + offset)
      check-all(rest, scale, offset, mix(hash, shown))

fun projection-test(n : int, round : int, start : int) : world int
  val p = new-planner()
  val scale = new-variable(10)
  val offset = new-variable(1000)
  val pairs = list(0, n - 1) fn(i)
    val source = new-variable(i)
    val target = new-variable(i)
    p.add(Stay(source), normal)
    p.add(Scale(source, target, scale, offset), required)
    (source, target)
  val (source, target) = pairs.last.default((scale, offset))
  p.change(source, 17 + round)
  val hash1 = mix(start, check(!target.value, (17 + round) * 10 + 1000))
  p.change(target, 1050)
  val hash2 = mix(hash1, check(!source.value, 5))
  p.change(scale, 5)
  val hash3 = pairs.check-all(5, 1000, hash2)
  p.change(offset, 2000)
  val hash4 = pairs.check-all(5, 2000, hash3)
  pairs.foreach fn((a, b))
    a.release
    b.release
  scale.release
  offset.release
  hash4

fun run(round : int, chain : int, projection : int) : world (int, int)
  if round == rounds then (chain, projection)
  else run(round + 1, chain-test(size, round, chain), projection-test(size, round, projection))

pub fun main()
  val (chain, projection) = run(0, 0, 0)
  println("chain " ++ chain.show)
  println("projection " ++ projection.show)
