let size = 1000
let rounds = 1000
let modulus = 1000003

enum Strength: Int, CaseIterable {
    case required, strongPreferred, preferred, strongDefault, normal, weakDefault, weakest

    func stronger(than other: Strength) -> Bool { rawValue < other.rawValue }
    func weaker(of other: Strength) -> Strength { rawValue > other.rawValue ? self : other }
}

enum Direction { case none, forward, backward }

final class Variable {
    var value: Int
    var constraints: [Constraint] = []
    var determinedBy: Constraint?
    var mark = 0
    var walk = Strength.weakest
    var stay = true

    init(_ value: Int) { self.value = value }

    func detach(_ c: Constraint) {
        constraints.remove(at: constraints.lastIndex { $0 === c }!)
    }

    func addConsumers(to todo: inout [Constraint]) {
        for c in constraints.reversed() where c !== determinedBy && c.isSatisfied { todo.append(c) }
    }

    func release() {
        constraints.removeAll()
        determinedBy = nil
    }
}

class Constraint {
    final let strength: Strength

    init(_ strength: Strength) { self.strength = strength }

    var isInput: Bool { false }
    var isSatisfied: Bool { fatalError("abstract") }
    var output: Variable { fatalError("abstract") }
    func connect() { fatalError("abstract") }
    func disconnect() { fatalError("abstract") }
    func markUnsatisfied() { fatalError("abstract") }
    func chooseMethod(_ mark: Int) { fatalError("abstract") }
    func markInputs(_ mark: Int) { fatalError("abstract") }
    func inputsKnown(_ mark: Int) -> Bool { fatalError("abstract") }
    func recalculate() { fatalError("abstract") }
    func execute() { fatalError("abstract") }
}

class Unary: Constraint {
    final let out: Variable
    final var satisfied = false

    init(_ out: Variable, _ strength: Strength) {
        self.out = out
        super.init(strength)
    }

    override var isSatisfied: Bool { satisfied }
    override var output: Variable { out }

    override func connect() {
        out.constraints.append(self)
        satisfied = false
    }

    override func disconnect() {
        out.detach(self)
        satisfied = false
    }

    override func markUnsatisfied() { satisfied = false }

    override func chooseMethod(_ mark: Int) {
        satisfied = out.mark != mark && strength.stronger(than: out.walk)
    }

    override func markInputs(_ mark: Int) {}
    override func inputsKnown(_ mark: Int) -> Bool { true }
    override func execute() {}

    override func recalculate() {
        out.walk = strength
        out.stay = !isInput
        if out.stay { execute() }
    }
}

final class Stay: Unary {}

final class Edit: Unary {
    override var isInput: Bool { true }
}

class Binary: Constraint {
    final let first: Variable
    final let second: Variable
    final var direction = Direction.none

    init(_ first: Variable, _ second: Variable, _ strength: Strength) {
        self.first = first
        self.second = second
        super.init(strength)
    }

    final var input: Variable { direction == .forward ? first : second }
    override var output: Variable { direction == .forward ? second : first }
    override var isSatisfied: Bool { direction != .none }

    override func connect() {
        first.constraints.append(self)
        second.constraints.append(self)
        direction = .none
    }

    override func disconnect() {
        first.detach(self)
        second.detach(self)
        direction = .none
    }

    override func markUnsatisfied() { direction = .none }

    private func towards(_ wanted: Direction, _ target: Variable) -> Direction {
        strength.stronger(than: target.walk) ? wanted : .none
    }

    override func chooseMethod(_ mark: Int) {
        if first.mark == mark {
            direction = second.mark == mark ? .none : towards(.forward, second)
        } else if second.mark == mark || second.walk.stronger(than: first.walk) {
            direction = towards(.backward, first)
        } else {
            direction = towards(.forward, second)
        }
    }

    override func markInputs(_ mark: Int) { input.mark = mark }

    override func inputsKnown(_ mark: Int) -> Bool {
        let input = self.input
        return input.mark == mark || input.stay || input.determinedBy == nil
    }

    override func recalculate() {
        let input = self.input
        let out = output
        out.walk = strength.weaker(of: input.walk)
        out.stay = input.stay
        if out.stay { execute() }
    }
}

final class Equality: Binary {
    override func execute() { output.value = input.value }
}

final class Scale: Binary {
    let scale: Variable
    let offset: Variable

    init(_ source: Variable, _ scale: Variable, _ offset: Variable, _ target: Variable, _ strength: Strength) {
        self.scale = scale
        self.offset = offset
        super.init(source, target, strength)
    }

    override func connect() {
        super.connect()
        scale.constraints.append(self)
        offset.constraints.append(self)
    }

    override func disconnect() {
        super.disconnect()
        scale.detach(self)
        offset.detach(self)
    }

    override func markInputs(_ mark: Int) {
        super.markInputs(mark)
        scale.mark = mark
        offset.mark = mark
    }

    override func execute() {
        if direction == .forward {
            second.value = first.value * scale.value + offset.value
        } else {
            first.value = (second.value - offset.value) / scale.value
        }
    }

    override func recalculate() {
        let input = self.input
        let out = output
        out.walk = strength.weaker(of: input.walk)
        out.stay = input.stay && scale.stay && offset.stay
        if out.stay { execute() }
    }
}

final class Planner {
    private var mark = 0

    private func nextMark() -> Int {
        mark += 1
        return mark
    }

    func add(_ c: Constraint) {
        c.connect()
        incrementalAdd(c)
    }

    func destroy(_ c: Constraint) {
        guard c.isSatisfied else {
            c.disconnect()
            return
        }
        let out = c.output
        c.disconnect()
        let unsatisfied = removePropagate(from: out)
        for strength in Strength.allCases where strength != .weakest {
            for d in unsatisfied.reversed() where d.strength == strength { incrementalAdd(d) }
        }
    }

    func extractPlan(_ edit: Constraint) -> [Constraint] {
        var plan: [Constraint] = []
        var todo: [Constraint] = []
        let mark = nextMark()
        if edit.isInput && edit.isSatisfied { todo.append(edit) }
        while let c = todo.popLast() {
            let out = c.output
            if out.mark != mark && c.inputsKnown(mark) {
                plan.append(c)
                out.mark = mark
                out.addConsumers(to: &todo)
            }
        }
        return plan
    }

    private func incrementalAdd(_ added: Constraint) {
        let mark = nextMark()
        var next: Constraint? = added
        while let c = next { next = satisfy(c, mark) }
    }

    private func satisfy(_ c: Constraint, _ mark: Int) -> Constraint? {
        c.chooseMethod(mark)
        guard c.isSatisfied else {
            precondition(c.strength != .required, "could not satisfy a required constraint")
            return nil
        }
        c.markInputs(mark)
        let out = c.output
        let overridden = out.determinedBy
        overridden?.markUnsatisfied()
        out.determinedBy = c
        addPropagate(c, mark)
        out.mark = mark
        return overridden
    }

    private func addPropagate(_ c: Constraint, _ mark: Int) {
        var todo = [c]
        while let d = todo.popLast() {
            let out = d.output
            precondition(out.mark != mark, "cycle encountered")
            d.recalculate()
            out.addConsumers(to: &todo)
        }
    }

    private func removePropagate(from out: Variable) -> [Constraint] {
        var unsatisfied: [Constraint] = []
        var todo: [Constraint] = []
        out.determinedBy = nil
        out.walk = .weakest
        out.stay = true
        var v = out
        while true {
            for c in v.constraints.reversed() where !c.isSatisfied { unsatisfied.append(c) }
            v.addConsumers(to: &todo)
            guard let c = todo.popLast() else { return unsatisfied }
            c.recalculate()
            v = c.output
        }
    }
}

func execute(_ plan: [Constraint]) {
    for c in plan { c.execute() }
}

func check(_ actual: Int, _ expected: Int) {
    precondition(actual == expected, "expected \(expected), got \(actual)")
}

func mix(_ hash: Int, _ value: Int) -> Int { (hash * 31 + value) % modulus }

func chainTest(_ n: Int, _ round: Int, _ start: Int) -> Int {
    let planner = Planner()
    let variables = (0...n).map { _ in Variable(0) }
    for i in 0..<n { planner.add(Equality(variables[i], variables[i + 1], .required)) }
    let first = variables[0]
    let last = variables[n]
    planner.add(Stay(last, .strongDefault))
    let edit = Edit(first, .preferred)
    planner.add(edit)
    let plan = planner.extractPlan(edit)
    var hash = start
    for i in 0..<100 {
        first.value = i + round
        execute(plan)
        check(last.value, i + round)
        hash = mix(hash, last.value)
    }
    planner.destroy(edit)
    for v in variables { v.release() }
    return hash
}

func change(_ planner: Planner, _ v: Variable, _ value: Int) {
    let edit = Edit(v, .preferred)
    planner.add(edit)
    let plan = planner.extractPlan(edit)
    for _ in 0..<10 {
        v.value = value
        execute(plan)
    }
    planner.destroy(edit)
}

func checkAll(_ sources: [Variable], _ targets: [Variable], _ scale: Int, _ offset: Int, _ start: Int) -> Int {
    var hash = start
    for (source, target) in zip(sources, targets) {
        check(target.value, source.value * scale + offset)
        hash = mix(hash, target.value)
    }
    return hash
}

func projectionTest(_ n: Int, _ round: Int, _ start: Int) -> Int {
    let planner = Planner()
    let scale = Variable(10)
    let offset = Variable(1000)
    let sources = (0..<n).map { Variable($0) }
    let targets = (0..<n).map { Variable($0) }
    for (source, target) in zip(sources, targets) {
        planner.add(Stay(source, .normal))
        planner.add(Scale(source, scale, offset, target, .required))
    }
    let source = sources[n - 1]
    let target = targets[n - 1]
    change(planner, source, 17 + round)
    check(target.value, (17 + round) * 10 + 1000)
    var hash = mix(start, target.value)
    change(planner, target, 1050)
    check(source.value, 5)
    hash = mix(hash, source.value)
    change(planner, scale, 5)
    hash = checkAll(sources, targets, 5, 1000, hash)
    change(planner, offset, 2000)
    hash = checkAll(sources, targets, 5, 2000, hash)
    for v in sources { v.release() }
    for v in targets { v.release() }
    scale.release()
    offset.release()
    return hash
}

func main() {
    var chain = 0
    var projection = 0
    for round in 0..<rounds {
        chain = chainTest(size, round, chain)
        projection = projectionTest(size, round, projection)
    }
    print("chain \(chain)\nprojection \(projection)")
}

main()
