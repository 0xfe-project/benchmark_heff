const SIZE = 1000
const ROUNDS = 1000
const MODULUS = 1000003

const REQUIRED = 0
const PREFERRED = 2
const STRONG_DEFAULT = 3
const NORMAL = 4
const WEAKEST = 6

const NONE = 0
const FORWARD = 1
const BACKWARD = 2

const stronger = (a, b) => a < b
const weakest = (a, b) => (a > b ? a : b)

class Variable {
  constructor(value) {
    this.value = value
    this.constraints = []
    this.determinedBy = null
    this.mark = 0
    this.walk = WEAKEST
    this.stay = true
  }

  detach(c) {
    this.constraints.splice(this.constraints.lastIndexOf(c), 1)
  }

  addConsumersTo(todo) {
    for (let i = this.constraints.length - 1; i >= 0; i--) {
      const c = this.constraints[i]
      if (c !== this.determinedBy && c.isSatisfied()) todo.push(c)
    }
  }
}

class Constraint {
  constructor(strength) {
    this.strength = strength
  }

  isInput() {
    return false
  }
}

class Unary extends Constraint {
  constructor(out, strength) {
    super(strength)
    this.out = out
    this.satisfied = false
  }

  connect() {
    this.out.constraints.push(this)
    this.satisfied = false
  }

  disconnect() {
    this.out.detach(this)
    this.satisfied = false
  }

  isSatisfied() {
    return this.satisfied
  }

  markUnsatisfied() {
    this.satisfied = false
  }

  chooseMethod(mark) {
    this.satisfied = this.out.mark !== mark && stronger(this.strength, this.out.walk)
  }

  markInputs(mark) {}

  inputsKnown(mark) {
    return true
  }

  output() {
    return this.out
  }

  execute() {}

  recalculate() {
    this.out.walk = this.strength
    this.out.stay = !this.isInput()
    if (this.out.stay) this.execute()
  }
}

class Stay extends Unary {}

class Edit extends Unary {
  isInput() {
    return true
  }
}

class Binary extends Constraint {
  constructor(first, second, strength) {
    super(strength)
    this.first = first
    this.second = second
    this.direction = NONE
  }

  connect() {
    this.first.constraints.push(this)
    this.second.constraints.push(this)
    this.direction = NONE
  }

  disconnect() {
    this.first.detach(this)
    this.second.detach(this)
    this.direction = NONE
  }

  isSatisfied() {
    return this.direction !== NONE
  }

  markUnsatisfied() {
    this.direction = NONE
  }

  towards(wanted, target) {
    return stronger(this.strength, target.walk) ? wanted : NONE
  }

  chooseMethod(mark) {
    const { first, second } = this
    if (first.mark === mark) this.direction = second.mark === mark ? NONE : this.towards(FORWARD, second)
    else if (second.mark === mark || stronger(second.walk, first.walk)) this.direction = this.towards(BACKWARD, first)
    else this.direction = this.towards(FORWARD, second)
  }

  input() {
    return this.direction === FORWARD ? this.first : this.second
  }

  output() {
    return this.direction === FORWARD ? this.second : this.first
  }

  markInputs(mark) {
    this.input().mark = mark
  }

  inputsKnown(mark) {
    const input = this.input()
    return input.mark === mark || input.stay || input.determinedBy === null
  }

  recalculate() {
    const input = this.input()
    const out = this.output()
    out.walk = weakest(this.strength, input.walk)
    out.stay = input.stay
    if (out.stay) this.execute()
  }
}

class Equality extends Binary {
  execute() {
    this.output().value = this.input().value
  }
}

class Scale extends Binary {
  constructor(source, scale, offset, target, strength) {
    super(source, target, strength)
    this.scale = scale
    this.offset = offset
  }

  connect() {
    super.connect()
    this.scale.constraints.push(this)
    this.offset.constraints.push(this)
  }

  disconnect() {
    super.disconnect()
    this.scale.detach(this)
    this.offset.detach(this)
  }

  markInputs(mark) {
    super.markInputs(mark)
    this.scale.mark = mark
    this.offset.mark = mark
  }

  execute() {
    const { first, second, scale, offset } = this
    if (this.direction === FORWARD) second.value = first.value * scale.value + offset.value
    else first.value = Math.trunc((second.value - offset.value) / scale.value)
  }

  recalculate() {
    const input = this.input()
    const out = this.output()
    out.walk = weakest(this.strength, input.walk)
    out.stay = input.stay && this.scale.stay && this.offset.stay
    if (out.stay) this.execute()
  }
}

class Planner {
  mark = 0

  add(c) {
    c.connect()
    this.incrementalAdd(c)
    return c
  }

  destroy(c) {
    if (!c.isSatisfied()) {
      c.disconnect()
      return
    }
    const out = c.output()
    c.disconnect()
    const unsatisfied = this.removePropagateFrom(out)
    for (let s = REQUIRED; s < WEAKEST; s++)
      for (let i = unsatisfied.length - 1; i >= 0; i--)
        if (unsatisfied[i].strength === s) this.incrementalAdd(unsatisfied[i])
  }

  extractPlan(edit) {
    const plan = []
    const todo = []
    const mark = ++this.mark
    if (edit.isInput() && edit.isSatisfied()) todo.push(edit)
    while (todo.length > 0) {
      const c = todo.pop()
      const out = c.output()
      if (out.mark !== mark && c.inputsKnown(mark)) {
        plan.push(c)
        out.mark = mark
        out.addConsumersTo(todo)
      }
    }
    return plan
  }

  incrementalAdd(added) {
    const mark = ++this.mark
    let c = added
    while (c !== null) c = this.satisfy(c, mark)
  }

  satisfy(c, mark) {
    c.chooseMethod(mark)
    if (!c.isSatisfied()) {
      if (c.strength === REQUIRED) throw new Error('could not satisfy a required constraint')
      return null
    }
    c.markInputs(mark)
    const out = c.output()
    const overridden = out.determinedBy
    if (overridden !== null) overridden.markUnsatisfied()
    out.determinedBy = c
    this.addPropagate(c, mark)
    out.mark = mark
    return overridden
  }

  addPropagate(c, mark) {
    const todo = [c]
    while (todo.length > 0) {
      const d = todo.pop()
      const out = d.output()
      if (out.mark === mark) throw new Error('cycle encountered')
      d.recalculate()
      out.addConsumersTo(todo)
    }
  }

  removePropagateFrom(out) {
    const unsatisfied = []
    const todo = []
    out.determinedBy = null
    out.walk = WEAKEST
    out.stay = true
    let v = out
    for (;;) {
      for (let i = v.constraints.length - 1; i >= 0; i--)
        if (!v.constraints[i].isSatisfied()) unsatisfied.push(v.constraints[i])
      v.addConsumersTo(todo)
      if (todo.length === 0) return unsatisfied
      const c = todo.pop()
      c.recalculate()
      v = c.output()
    }
  }
}

function execute(plan) {
  for (let i = 0; i < plan.length; i++) plan[i].execute()
}

function check(actual, expected) {
  if (actual !== expected) throw new Error(`expected ${expected}, got ${actual}`)
}

const mix = (hash, value) => (hash * 31 + value) % MODULUS

function chainTest(n, round, start) {
  const planner = new Planner()
  const variables = Array.from({ length: n + 1 }, () => new Variable(0))
  for (let i = 0; i < n; i++) planner.add(new Equality(variables[i], variables[i + 1], REQUIRED))
  const first = variables[0]
  const last = variables[n]
  planner.add(new Stay(last, STRONG_DEFAULT))
  const edit = planner.add(new Edit(first, PREFERRED))
  const plan = planner.extractPlan(edit)
  let hash = start
  for (let i = 0; i < 100; i++) {
    first.value = i + round
    execute(plan)
    check(last.value, i + round)
    hash = mix(hash, last.value)
  }
  planner.destroy(edit)
  return hash
}

function change(planner, v, value) {
  const edit = planner.add(new Edit(v, PREFERRED))
  const plan = planner.extractPlan(edit)
  for (let i = 0; i < 10; i++) {
    v.value = value
    execute(plan)
  }
  planner.destroy(edit)
}

function checkAll(sources, targets, scale, offset, start) {
  let hash = start
  for (let i = 0; i < sources.length; i++) {
    check(targets[i].value, sources[i].value * scale + offset)
    hash = mix(hash, targets[i].value)
  }
  return hash
}

function projectionTest(n, round, start) {
  const planner = new Planner()
  const scale = new Variable(10)
  const offset = new Variable(1000)
  const sources = []
  const targets = []
  for (let i = 0; i < n; i++) {
    sources.push(new Variable(i))
    targets.push(new Variable(i))
    planner.add(new Stay(sources[i], NORMAL))
    planner.add(new Scale(sources[i], scale, offset, targets[i], REQUIRED))
  }
  const source = sources[n - 1]
  const target = targets[n - 1]
  change(planner, source, 17 + round)
  check(target.value, (17 + round) * 10 + 1000)
  let hash = mix(start, target.value)
  change(planner, target, 1050)
  check(source.value, 5)
  hash = mix(hash, source.value)
  change(planner, scale, 5)
  hash = checkAll(sources, targets, 5, 1000, hash)
  change(planner, offset, 2000)
  return checkAll(sources, targets, 5, 2000, hash)
}

let chain = 0
let projection = 0
for (let round = 0; round < ROUNDS; round++) {
  chain = chainTest(SIZE, round, chain)
  projection = projectionTest(SIZE, round, projection)
}
console.log(`chain ${chain}\nprojection ${projection}`)
