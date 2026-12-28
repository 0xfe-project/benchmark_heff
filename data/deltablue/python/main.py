SIZE = 1000
ROUNDS = 1000
MODULUS = 1000003

REQUIRED, STRONG_PREFERRED, PREFERRED, STRONG_DEFAULT, NORMAL, WEAK_DEFAULT, WEAKEST = range(7)
NONE, FORWARD, BACKWARD = range(3)


class Variable:
    __slots__ = ("value", "constraints", "determined_by", "mark", "walk", "stay")

    def __init__(self, value):
        self.value = value
        self.constraints = []
        self.determined_by = None
        self.mark = 0
        self.walk = WEAKEST
        self.stay = True

    def detach(self, constraint):
        i = len(self.constraints) - 1
        while self.constraints[i] is not constraint:
            i -= 1
        del self.constraints[i]

    def add_consumers_to(self, todo):
        determining = self.determined_by
        for c in reversed(self.constraints):
            if c is not determining and c.is_satisfied():
                todo.append(c)


class Unary:
    __slots__ = ("strength", "out", "satisfied")
    is_input = False

    def __init__(self, out, strength):
        self.strength = strength
        self.out = out
        self.satisfied = False

    def connect(self):
        self.out.constraints.append(self)
        self.satisfied = False

    def disconnect(self):
        self.out.detach(self)
        self.satisfied = False

    def is_satisfied(self):
        return self.satisfied

    def mark_unsatisfied(self):
        self.satisfied = False

    def choose_method(self, mark):
        self.satisfied = self.out.mark != mark and self.strength < self.out.walk

    def mark_inputs(self, mark):
        pass

    def inputs_known(self, mark):
        return True

    def output(self):
        return self.out

    def execute(self):
        pass

    def recalculate(self):
        self.out.walk = self.strength
        self.out.stay = not self.is_input
        if self.out.stay:
            self.execute()


class Stay(Unary):
    __slots__ = ()


class Edit(Unary):
    __slots__ = ()
    is_input = True


class Binary:
    __slots__ = ("strength", "first", "second", "direction")
    is_input = False

    def __init__(self, first, second, strength):
        self.strength = strength
        self.first = first
        self.second = second
        self.direction = NONE

    def connect(self):
        self.first.constraints.append(self)
        self.second.constraints.append(self)
        self.direction = NONE

    def disconnect(self):
        self.first.detach(self)
        self.second.detach(self)
        self.direction = NONE

    def is_satisfied(self):
        return self.direction != NONE

    def mark_unsatisfied(self):
        self.direction = NONE

    def towards(self, wanted, target):
        return wanted if self.strength < target.walk else NONE

    def choose_method(self, mark):
        first, second = self.first, self.second
        if first.mark == mark:
            self.direction = NONE if second.mark == mark else self.towards(FORWARD, second)
        elif second.mark == mark or second.walk < first.walk:
            self.direction = self.towards(BACKWARD, first)
        else:
            self.direction = self.towards(FORWARD, second)

    def input(self):
        return self.first if self.direction == FORWARD else self.second

    def output(self):
        return self.second if self.direction == FORWARD else self.first

    def mark_inputs(self, mark):
        self.input().mark = mark

    def inputs_known(self, mark):
        source = self.input()
        return source.mark == mark or source.stay or source.determined_by is None

    def recalculate(self):
        source, out = self.input(), self.output()
        out.walk = max(self.strength, source.walk)
        out.stay = source.stay
        if out.stay:
            self.execute()


class Equality(Binary):
    __slots__ = ()

    def execute(self):
        if self.direction == FORWARD:
            self.second.value = self.first.value
        else:
            self.first.value = self.second.value


class Scale(Binary):
    __slots__ = ("scale", "offset")

    def __init__(self, source, scale, offset, target, strength):
        super().__init__(source, target, strength)
        self.scale = scale
        self.offset = offset

    def connect(self):
        super().connect()
        self.scale.constraints.append(self)
        self.offset.constraints.append(self)

    def disconnect(self):
        super().disconnect()
        self.scale.detach(self)
        self.offset.detach(self)

    def mark_inputs(self, mark):
        super().mark_inputs(mark)
        self.scale.mark = mark
        self.offset.mark = mark

    def execute(self):
        if self.direction == FORWARD:
            self.second.value = self.first.value * self.scale.value + self.offset.value
        else:
            self.first.value = (self.second.value - self.offset.value) // self.scale.value

    def recalculate(self):
        source, out = self.input(), self.output()
        out.walk = max(self.strength, source.walk)
        out.stay = source.stay and self.scale.stay and self.offset.stay
        if out.stay:
            self.execute()


class Planner:
    def __init__(self):
        self.mark = 0

    def next_mark(self):
        self.mark += 1
        return self.mark

    def add(self, constraint):
        constraint.connect()
        self.incremental_add(constraint)
        return constraint

    def destroy(self, constraint):
        if not constraint.is_satisfied():
            constraint.disconnect()
            return
        out = constraint.output()
        constraint.disconnect()
        unsatisfied = self.remove_propagate_from(out)
        for strength in range(REQUIRED, WEAKEST):
            for c in reversed(unsatisfied):
                if c.strength == strength:
                    self.incremental_add(c)

    def extract_plan(self, edit):
        plan, todo = [], []
        mark = self.next_mark()
        if edit.is_input and edit.is_satisfied():
            todo.append(edit)
        while todo:
            c = todo.pop()
            out = c.output()
            if out.mark != mark and c.inputs_known(mark):
                plan.append(c)
                out.mark = mark
                out.add_consumers_to(todo)
        return plan

    def incremental_add(self, constraint):
        mark = self.next_mark()
        while constraint is not None:
            constraint = self.satisfy(constraint, mark)

    def satisfy(self, constraint, mark):
        constraint.choose_method(mark)
        if not constraint.is_satisfied():
            if constraint.strength == REQUIRED:
                raise RuntimeError("could not satisfy a required constraint")
            return None
        constraint.mark_inputs(mark)
        out = constraint.output()
        overridden = out.determined_by
        if overridden is not None:
            overridden.mark_unsatisfied()
        out.determined_by = constraint
        self.add_propagate(constraint, mark)
        out.mark = mark
        return overridden

    def add_propagate(self, constraint, mark):
        todo = [constraint]
        while todo:
            c = todo.pop()
            out = c.output()
            if out.mark == mark:
                raise RuntimeError("cycle encountered")
            c.recalculate()
            out.add_consumers_to(todo)

    def remove_propagate_from(self, out):
        unsatisfied, todo = [], []
        out.determined_by = None
        out.walk = WEAKEST
        out.stay = True
        variable = out
        while True:
            for c in reversed(variable.constraints):
                if not c.is_satisfied():
                    unsatisfied.append(c)
            variable.add_consumers_to(todo)
            if not todo:
                return unsatisfied
            c = todo.pop()
            c.recalculate()
            variable = c.output()


def execute(plan):
    for c in plan:
        c.execute()


def check(actual, expected):
    if actual != expected:
        raise RuntimeError(f"expected {expected}, got {actual}")


def mix(digest, value):
    return (digest * 31 + value) % MODULUS


def chain_test(n, round_number, digest):
    planner = Planner()
    variables = [Variable(0) for _ in range(n + 1)]
    for i in range(n):
        planner.add(Equality(variables[i], variables[i + 1], REQUIRED))
    first, last = variables[0], variables[n]
    planner.add(Stay(last, STRONG_DEFAULT))
    edit = planner.add(Edit(first, PREFERRED))
    plan = planner.extract_plan(edit)
    for i in range(100):
        first.value = i + round_number
        execute(plan)
        check(last.value, i + round_number)
        digest = mix(digest, last.value)
    planner.destroy(edit)
    return digest


def change(planner, variable, value):
    edit = planner.add(Edit(variable, PREFERRED))
    plan = planner.extract_plan(edit)
    for _ in range(10):
        variable.value = value
        execute(plan)
    planner.destroy(edit)


def check_all(sources, targets, scale, offset, digest):
    for source, target in zip(sources, targets):
        check(target.value, source.value * scale + offset)
        digest = mix(digest, target.value)
    return digest


def projection_test(n, round_number, digest):
    planner = Planner()
    scale, offset = Variable(10), Variable(1000)
    sources = [Variable(i) for i in range(n)]
    targets = [Variable(i) for i in range(n)]
    for source, target in zip(sources, targets):
        planner.add(Stay(source, NORMAL))
        planner.add(Scale(source, scale, offset, target, REQUIRED))
    source, target = sources[-1], targets[-1]
    change(planner, source, 17 + round_number)
    check(target.value, (17 + round_number) * 10 + 1000)
    digest = mix(digest, target.value)
    change(planner, target, 1050)
    check(source.value, 5)
    digest = mix(digest, source.value)
    change(planner, scale, 5)
    digest = check_all(sources, targets, 5, 1000, digest)
    change(planner, offset, 2000)
    return check_all(sources, targets, 5, 2000, digest)


def main():
    chain = projection = 0
    for round_number in range(ROUNDS):
        chain = chain_test(SIZE, round_number, chain)
        projection = projection_test(SIZE, round_number, projection)
    print(f"chain {chain}\nprojection {projection}")


main()
