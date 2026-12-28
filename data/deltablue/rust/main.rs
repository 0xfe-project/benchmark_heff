const SIZE: usize = 1000;
const ROUNDS: i64 = 1000;
const MODULUS: i64 = 1000003;

#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
enum Strength {
    Required,
    StrongPreferred,
    Preferred,
    StrongDefault,
    Normal,
    WeakDefault,
    Weakest,
}

const ADDABLE: [Strength; 6] = [
    Strength::Required,
    Strength::StrongPreferred,
    Strength::Preferred,
    Strength::StrongDefault,
    Strength::Normal,
    Strength::WeakDefault,
];

impl Strength {
    fn stronger(self, other: Strength) -> bool {
        self < other
    }
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Direction {
    None,
    Forward,
    Backward,
}

#[derive(Clone, Copy, PartialEq, Eq)]
struct VariableId(usize);

#[derive(Clone, Copy, PartialEq, Eq)]
struct ConstraintId(usize);

struct Variable {
    value: i64,
    constraints: Vec<ConstraintId>,
    determined_by: Option<ConstraintId>,
    mark: u64,
    walk: Strength,
    stay: bool,
}

#[derive(Clone, Copy)]
enum Kind {
    Stay(VariableId),
    Edit(VariableId),
    Equality(VariableId, VariableId),
    Scale { source: VariableId, target: VariableId, scale: VariableId, offset: VariableId },
}

struct Constraint {
    kind: Kind,
    strength: Strength,
    direction: Direction,
}

#[derive(Default)]
struct Planner {
    variables: Vec<Variable>,
    constraints: Vec<Constraint>,
    mark: u64,
}

impl Planner {
    fn variable(&mut self, value: i64) -> VariableId {
        self.variables.push(Variable {
            value,
            constraints: Vec::new(),
            determined_by: None,
            mark: 0,
            walk: Strength::Weakest,
            stay: true,
        });
        VariableId(self.variables.len() - 1)
    }

    fn at(&self, v: VariableId) -> &Variable {
        &self.variables[v.0]
    }

    fn at_mut(&mut self, v: VariableId) -> &mut Variable {
        &mut self.variables[v.0]
    }

    fn next_mark(&mut self) -> u64 {
        self.mark += 1;
        self.mark
    }

    fn is_satisfied(&self, c: ConstraintId) -> bool {
        self.constraints[c.0].direction != Direction::None
    }

    fn input(&self, c: ConstraintId) -> Option<VariableId> {
        let Constraint { kind, direction, .. } = self.constraints[c.0];
        match kind {
            Kind::Stay(_) | Kind::Edit(_) => None,
            Kind::Equality(first, second) | Kind::Scale { source: first, target: second, .. } => {
                Some(if direction == Direction::Forward { first } else { second })
            }
        }
    }

    fn output(&self, c: ConstraintId) -> VariableId {
        let Constraint { kind, direction, .. } = self.constraints[c.0];
        match kind {
            Kind::Stay(v) | Kind::Edit(v) => v,
            Kind::Equality(first, second) | Kind::Scale { source: first, target: second, .. } => {
                if direction == Direction::Forward { second } else { first }
            }
        }
    }

    fn each_variable(&mut self, c: ConstraintId, act: impl Fn(&mut Variable)) {
        match self.constraints[c.0].kind {
            Kind::Stay(v) | Kind::Edit(v) => act(self.at_mut(v)),
            Kind::Equality(first, second) => {
                act(self.at_mut(first));
                act(self.at_mut(second));
            }
            Kind::Scale { source, target, scale, offset } => {
                act(self.at_mut(source));
                act(self.at_mut(target));
                act(self.at_mut(scale));
                act(self.at_mut(offset));
            }
        }
    }

    fn disconnect(&mut self, c: ConstraintId) {
        self.each_variable(c, |v| {
            let i = v.constraints.iter().rposition(|&d| d == c).unwrap();
            v.constraints.remove(i);
        });
        self.constraints[c.0].direction = Direction::None;
    }

    fn choose_method(&mut self, c: ConstraintId, mark: u64) {
        let Constraint { kind, strength, .. } = self.constraints[c.0];
        let towards = |wanted, target: &Variable| {
            if strength.stronger(target.walk) { wanted } else { Direction::None }
        };
        let direction = match kind {
            Kind::Stay(v) | Kind::Edit(v) => {
                let out = self.at(v);
                if out.mark == mark { Direction::None } else { towards(Direction::Forward, out) }
            }
            Kind::Equality(first, second) | Kind::Scale { source: first, target: second, .. } => {
                let (first, second) = (self.at(first), self.at(second));
                match (first.mark == mark, second.mark == mark) {
                    (true, true) => Direction::None,
                    (true, false) => towards(Direction::Forward, second),
                    (false, true) => towards(Direction::Backward, first),
                    (false, false) if second.walk.stronger(first.walk) => towards(Direction::Backward, first),
                    (false, false) => towards(Direction::Forward, second),
                }
            }
        };
        self.constraints[c.0].direction = direction;
    }

    fn mark_inputs(&mut self, c: ConstraintId, mark: u64) {
        if let Some(input) = self.input(c) {
            self.at_mut(input).mark = mark;
        }
        if let Kind::Scale { scale, offset, .. } = self.constraints[c.0].kind {
            self.at_mut(scale).mark = mark;
            self.at_mut(offset).mark = mark;
        }
    }

    fn inputs_known(&self, c: ConstraintId, mark: u64) -> bool {
        self.input(c).is_none_or(|input| {
            let input = self.at(input);
            input.mark == mark || input.stay || input.determined_by.is_none()
        })
    }

    fn execute(&mut self, c: ConstraintId) {
        let Constraint { kind, direction, .. } = self.constraints[c.0];
        match (kind, direction) {
            (Kind::Stay(_) | Kind::Edit(_), _) => {}
            (Kind::Equality(first, second), Direction::Forward) => self.at_mut(second).value = self.at(first).value,
            (Kind::Equality(first, second), _) => self.at_mut(first).value = self.at(second).value,
            (Kind::Scale { source, target, scale, offset }, Direction::Forward) => {
                self.at_mut(target).value = self.at(source).value * self.at(scale).value + self.at(offset).value
            }
            (Kind::Scale { source, target, scale, offset }, _) => {
                self.at_mut(source).value = (self.at(target).value - self.at(offset).value) / self.at(scale).value
            }
        }
    }

    fn recalculate(&mut self, c: ConstraintId) {
        let Constraint { kind, strength, .. } = self.constraints[c.0];
        let (walk, stay) = match kind {
            Kind::Stay(_) => (strength, true),
            Kind::Edit(_) => (strength, false),
            Kind::Equality(..) => {
                let input = self.at(self.input(c).unwrap());
                (strength.max(input.walk), input.stay)
            }
            Kind::Scale { scale, offset, .. } => {
                let input = self.at(self.input(c).unwrap());
                (strength.max(input.walk), input.stay && self.at(scale).stay && self.at(offset).stay)
            }
        };
        let out = self.output(c);
        let out = self.at_mut(out);
        out.walk = walk;
        out.stay = stay;
        if stay {
            self.execute(c);
        }
    }

    fn add_consumers(&self, v: VariableId, todo: &mut Vec<ConstraintId>) {
        let v = self.at(v);
        let consumers = v.constraints.iter().rev().copied();
        todo.extend(consumers.filter(|&c| Some(c) != v.determined_by && self.is_satisfied(c)));
    }

    fn add(&mut self, kind: Kind, strength: Strength) -> ConstraintId {
        let c = ConstraintId(self.constraints.len());
        self.constraints.push(Constraint { kind, strength, direction: Direction::None });
        self.each_variable(c, |v| v.constraints.push(c));
        self.incremental_add(c);
        c
    }

    fn destroy(&mut self, c: ConstraintId) {
        if !self.is_satisfied(c) {
            self.disconnect(c);
            return;
        }
        let out = self.output(c);
        self.disconnect(c);
        let unsatisfied = self.remove_propagate_from(out);
        for strength in ADDABLE {
            for &d in unsatisfied.iter().rev() {
                if self.constraints[d.0].strength == strength {
                    self.incremental_add(d);
                }
            }
        }
    }

    fn incremental_add(&mut self, c: ConstraintId) {
        let mark = self.next_mark();
        let mut next = Some(c);
        while let Some(c) = next {
            next = self.satisfy(c, mark);
        }
    }

    fn satisfy(&mut self, c: ConstraintId, mark: u64) -> Option<ConstraintId> {
        self.choose_method(c, mark);
        if !self.is_satisfied(c) {
            assert!(self.constraints[c.0].strength != Strength::Required, "could not satisfy a required constraint");
            return None;
        }
        self.mark_inputs(c, mark);
        let out = self.output(c);
        let overridden = self.at_mut(out).determined_by.replace(c);
        if let Some(d) = overridden {
            self.constraints[d.0].direction = Direction::None;
        }
        self.add_propagate(c, mark);
        self.at_mut(out).mark = mark;
        overridden
    }

    fn add_propagate(&mut self, c: ConstraintId, mark: u64) {
        let mut todo = vec![c];
        while let Some(d) = todo.pop() {
            let out = self.output(d);
            assert!(self.at(out).mark != mark, "cycle encountered");
            self.recalculate(d);
            self.add_consumers(out, &mut todo);
        }
    }

    fn remove_propagate_from(&mut self, out: VariableId) -> Vec<ConstraintId> {
        let mut unsatisfied = Vec::new();
        let mut todo = Vec::new();
        let variable = self.at_mut(out);
        variable.determined_by = None;
        variable.walk = Strength::Weakest;
        variable.stay = true;
        let mut v = out;
        loop {
            let attached = self.at(v).constraints.iter().rev().copied();
            unsatisfied.extend(attached.filter(|&c| !self.is_satisfied(c)));
            self.add_consumers(v, &mut todo);
            let Some(c) = todo.pop() else { return unsatisfied };
            self.recalculate(c);
            v = self.output(c);
        }
    }

    fn extract_plan(&mut self, edit: ConstraintId) -> Vec<ConstraintId> {
        let mut plan = Vec::new();
        let mut todo = Vec::new();
        let mark = self.next_mark();
        if matches!(self.constraints[edit.0].kind, Kind::Edit(_)) && self.is_satisfied(edit) {
            todo.push(edit);
        }
        while let Some(c) = todo.pop() {
            let out = self.output(c);
            if self.at(out).mark != mark && self.inputs_known(c, mark) {
                plan.push(c);
                self.at_mut(out).mark = mark;
                self.add_consumers(out, &mut todo);
            }
        }
        plan
    }

    fn execute_plan(&mut self, plan: &[ConstraintId]) {
        for &c in plan {
            self.execute(c);
        }
    }

    fn change(&mut self, v: VariableId, value: i64) {
        let edit = self.add(Kind::Edit(v), Strength::Preferred);
        let plan = self.extract_plan(edit);
        for _ in 0..10 {
            self.at_mut(v).value = value;
            self.execute_plan(&plan);
        }
        self.destroy(edit);
    }
}

fn mix(hash: i64, value: i64) -> i64 {
    (hash * 31 + value) % MODULUS
}

fn chain_test(n: usize, round: i64, mut hash: i64) -> i64 {
    let mut planner = Planner::default();
    let variables: Vec<_> = (0..=n).map(|_| planner.variable(0)).collect();
    for pair in variables.windows(2) {
        planner.add(Kind::Equality(pair[0], pair[1]), Strength::Required);
    }
    let (first, last) = (variables[0], variables[n]);
    planner.add(Kind::Stay(last), Strength::StrongDefault);
    let edit = planner.add(Kind::Edit(first), Strength::Preferred);
    let plan = planner.extract_plan(edit);
    for i in 0..100 {
        planner.at_mut(first).value = i + round;
        planner.execute_plan(&plan);
        assert_eq!(planner.at(last).value, i + round);
        hash = mix(hash, planner.at(last).value);
    }
    planner.destroy(edit);
    hash
}

fn check_all(planner: &Planner, pairs: &[(VariableId, VariableId)], scale: i64, offset: i64, hash: i64) -> i64 {
    pairs.iter().fold(hash, |hash, &(source, target)| {
        let value = planner.at(target).value;
        assert_eq!(value, planner.at(source).value * scale + offset);
        mix(hash, value)
    })
}

fn projection_test(n: usize, round: i64, mut hash: i64) -> i64 {
    let mut planner = Planner::default();
    let (scale, offset) = (planner.variable(10), planner.variable(1000));
    let mut pairs = Vec::with_capacity(n);
    for i in 0..n as i64 {
        let (source, target) = (planner.variable(i), planner.variable(i));
        planner.add(Kind::Stay(source), Strength::Normal);
        planner.add(Kind::Scale { source, target, scale, offset }, Strength::Required);
        pairs.push((source, target));
    }
    let (source, target) = pairs[n - 1];
    planner.change(source, 17 + round);
    assert_eq!(planner.at(target).value, (17 + round) * 10 + 1000);
    hash = mix(hash, planner.at(target).value);
    planner.change(target, 1050);
    assert_eq!(planner.at(source).value, 5);
    hash = mix(hash, planner.at(source).value);
    planner.change(scale, 5);
    hash = check_all(&planner, &pairs, 5, 1000, hash);
    planner.change(offset, 2000);
    check_all(&planner, &pairs, 5, 2000, hash)
}

fn main() {
    let (mut chain, mut projection) = (0, 0);
    for round in 0..ROUNDS {
        chain = chain_test(SIZE, round, chain);
        projection = projection_test(SIZE, round, projection);
    }
    println!("chain {chain}\nprojection {projection}");
}
