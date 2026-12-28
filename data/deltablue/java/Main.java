import java.util.ArrayList;

public final class Main {
    static final int SIZE = 1000;
    static final int ROUNDS = 1000;
    static final long MODULUS = 1000003;

    static final int REQUIRED = 0;
    static final int PREFERRED = 2;
    static final int STRONG_DEFAULT = 3;
    static final int NORMAL = 4;
    static final int WEAKEST = 6;

    enum Direction { NONE, FORWARD, BACKWARD }

    static boolean stronger(int a, int b) {
        return a < b;
    }

    static int weakest(int a, int b) {
        return Math.max(a, b);
    }

    static final class Variable {
        long value;
        final ArrayList<Constraint> constraints = new ArrayList<>();
        Constraint determinedBy;
        long mark;
        int walk = WEAKEST;
        boolean stay = true;

        Variable(long value) {
            this.value = value;
        }

        void detach(Constraint c) {
            int i = constraints.size() - 1;
            while (constraints.get(i) != c) i--;
            constraints.remove(i);
        }

        void addConsumersTo(ArrayList<Constraint> todo) {
            for (int i = constraints.size() - 1; i >= 0; i--) {
                Constraint c = constraints.get(i);
                if (c != determinedBy && c.isSatisfied()) todo.add(c);
            }
        }
    }

    abstract static class Constraint {
        final int strength;

        Constraint(int strength) {
            this.strength = strength;
        }

        abstract void connect();
        abstract void disconnect();
        abstract boolean isSatisfied();
        abstract void markUnsatisfied();
        abstract void chooseMethod(long mark);
        abstract void markInputs(long mark);
        abstract boolean inputsKnown(long mark);
        abstract Variable output();
        abstract void recalculate();
        abstract void execute();

        boolean isInput() {
            return false;
        }
    }

    abstract static class Unary extends Constraint {
        final Variable output;
        boolean satisfied;

        Unary(Variable output, int strength) {
            super(strength);
            this.output = output;
        }

        @Override void connect() {
            output.constraints.add(this);
            satisfied = false;
        }

        @Override void disconnect() {
            output.detach(this);
            satisfied = false;
        }

        @Override boolean isSatisfied() {
            return satisfied;
        }

        @Override void markUnsatisfied() {
            satisfied = false;
        }

        @Override void chooseMethod(long mark) {
            satisfied = output.mark != mark && stronger(strength, output.walk);
        }

        @Override void markInputs(long mark) {}

        @Override boolean inputsKnown(long mark) {
            return true;
        }

        @Override Variable output() {
            return output;
        }

        @Override void recalculate() {
            output.walk = strength;
            output.stay = !isInput();
            if (output.stay) execute();
        }

        @Override void execute() {}
    }

    static final class Stay extends Unary {
        Stay(Variable output, int strength) {
            super(output, strength);
        }
    }

    static final class Edit extends Unary {
        Edit(Variable output, int strength) {
            super(output, strength);
        }

        @Override boolean isInput() {
            return true;
        }
    }

    abstract static class Binary extends Constraint {
        final Variable first;
        final Variable second;
        Direction direction = Direction.NONE;

        Binary(Variable first, Variable second, int strength) {
            super(strength);
            this.first = first;
            this.second = second;
        }

        @Override void connect() {
            first.constraints.add(this);
            second.constraints.add(this);
            direction = Direction.NONE;
        }

        @Override void disconnect() {
            first.detach(this);
            second.detach(this);
            direction = Direction.NONE;
        }

        @Override boolean isSatisfied() {
            return direction != Direction.NONE;
        }

        @Override void markUnsatisfied() {
            direction = Direction.NONE;
        }

        private Direction towards(Direction wanted, Variable target) {
            return stronger(strength, target.walk) ? wanted : Direction.NONE;
        }

        @Override void chooseMethod(long mark) {
            if (first.mark == mark) direction = second.mark == mark ? Direction.NONE : towards(Direction.FORWARD, second);
            else if (second.mark == mark || stronger(second.walk, first.walk)) direction = towards(Direction.BACKWARD, first);
            else direction = towards(Direction.FORWARD, second);
        }

        Variable input() {
            return direction == Direction.FORWARD ? first : second;
        }

        @Override Variable output() {
            return direction == Direction.FORWARD ? second : first;
        }

        @Override void markInputs(long mark) {
            input().mark = mark;
        }

        @Override boolean inputsKnown(long mark) {
            Variable in = input();
            return in.mark == mark || in.stay || in.determinedBy == null;
        }

        @Override void recalculate() {
            Variable in = input();
            Variable out = output();
            out.walk = weakest(strength, in.walk);
            out.stay = in.stay;
            if (out.stay) execute();
        }
    }

    static final class Equality extends Binary {
        Equality(Variable first, Variable second, int strength) {
            super(first, second, strength);
        }

        @Override void execute() {
            output().value = input().value;
        }
    }

    static final class Scale extends Binary {
        final Variable scale;
        final Variable offset;

        Scale(Variable source, Variable scale, Variable offset, Variable target, int strength) {
            super(source, target, strength);
            this.scale = scale;
            this.offset = offset;
        }

        @Override void connect() {
            super.connect();
            scale.constraints.add(this);
            offset.constraints.add(this);
        }

        @Override void disconnect() {
            super.disconnect();
            scale.detach(this);
            offset.detach(this);
        }

        @Override void markInputs(long mark) {
            super.markInputs(mark);
            scale.mark = mark;
            offset.mark = mark;
        }

        @Override void execute() {
            if (direction == Direction.FORWARD) second.value = first.value * scale.value + offset.value;
            else first.value = (second.value - offset.value) / scale.value;
        }

        @Override void recalculate() {
            Variable in = input();
            Variable out = output();
            out.walk = weakest(strength, in.walk);
            out.stay = in.stay && scale.stay && offset.stay;
            if (out.stay) execute();
        }
    }

    static final class Planner {
        private long mark;

        <C extends Constraint> C add(C c) {
            c.connect();
            incrementalAdd(c);
            return c;
        }

        void destroy(Constraint c) {
            if (!c.isSatisfied()) {
                c.disconnect();
                return;
            }
            Variable out = c.output();
            c.disconnect();
            ArrayList<Constraint> unsatisfied = removePropagateFrom(out);
            for (int s = REQUIRED; s < WEAKEST; s++)
                for (int i = unsatisfied.size() - 1; i >= 0; i--)
                    if (unsatisfied.get(i).strength == s) incrementalAdd(unsatisfied.get(i));
        }

        ArrayList<Constraint> extractPlan(Constraint edit) {
            ArrayList<Constraint> plan = new ArrayList<>();
            ArrayList<Constraint> todo = new ArrayList<>();
            long mark = ++this.mark;
            if (edit.isInput() && edit.isSatisfied()) todo.add(edit);
            while (!todo.isEmpty()) {
                Constraint c = todo.removeLast();
                Variable out = c.output();
                if (out.mark != mark && c.inputsKnown(mark)) {
                    plan.add(c);
                    out.mark = mark;
                    out.addConsumersTo(todo);
                }
            }
            return plan;
        }

        private void incrementalAdd(Constraint added) {
            long mark = ++this.mark;
            for (Constraint c = added; c != null; ) c = satisfy(c, mark);
        }

        private Constraint satisfy(Constraint c, long mark) {
            c.chooseMethod(mark);
            if (!c.isSatisfied()) {
                if (c.strength == REQUIRED) throw new IllegalStateException("could not satisfy a required constraint");
                return null;
            }
            c.markInputs(mark);
            Variable out = c.output();
            Constraint overridden = out.determinedBy;
            if (overridden != null) overridden.markUnsatisfied();
            out.determinedBy = c;
            addPropagate(c, mark);
            out.mark = mark;
            return overridden;
        }

        private void addPropagate(Constraint c, long mark) {
            ArrayList<Constraint> todo = new ArrayList<>();
            todo.add(c);
            while (!todo.isEmpty()) {
                Constraint d = todo.removeLast();
                Variable out = d.output();
                if (out.mark == mark) throw new IllegalStateException("cycle encountered");
                d.recalculate();
                out.addConsumersTo(todo);
            }
        }

        private ArrayList<Constraint> removePropagateFrom(Variable out) {
            ArrayList<Constraint> unsatisfied = new ArrayList<>();
            ArrayList<Constraint> todo = new ArrayList<>();
            out.determinedBy = null;
            out.walk = WEAKEST;
            out.stay = true;
            Variable v = out;
            while (true) {
                for (int i = v.constraints.size() - 1; i >= 0; i--)
                    if (!v.constraints.get(i).isSatisfied()) unsatisfied.add(v.constraints.get(i));
                v.addConsumersTo(todo);
                if (todo.isEmpty()) return unsatisfied;
                Constraint c = todo.removeLast();
                c.recalculate();
                v = c.output();
            }
        }
    }

    static void execute(ArrayList<Constraint> plan) {
        for (Constraint c : plan) c.execute();
    }

    static void check(long actual, long expected) {
        if (actual != expected) throw new IllegalStateException("expected " + expected + ", got " + actual);
    }

    static long mix(long hash, long value) {
        return (hash * 31 + value) % MODULUS;
    }

    static long chainTest(int n, int round, long hash) {
        Planner planner = new Planner();
        Variable[] variables = new Variable[n + 1];
        for (int i = 0; i <= n; i++) variables[i] = new Variable(0);
        for (int i = 0; i < n; i++) planner.add(new Equality(variables[i], variables[i + 1], REQUIRED));
        Variable first = variables[0];
        Variable last = variables[n];
        planner.add(new Stay(last, STRONG_DEFAULT));
        Edit edit = planner.add(new Edit(first, PREFERRED));
        ArrayList<Constraint> plan = planner.extractPlan(edit);
        for (int i = 0; i < 100; i++) {
            first.value = i + round;
            execute(plan);
            check(last.value, i + round);
            hash = mix(hash, last.value);
        }
        planner.destroy(edit);
        return hash;
    }

    static void change(Planner planner, Variable v, long value) {
        Edit edit = planner.add(new Edit(v, PREFERRED));
        ArrayList<Constraint> plan = planner.extractPlan(edit);
        for (int i = 0; i < 10; i++) {
            v.value = value;
            execute(plan);
        }
        planner.destroy(edit);
    }

    static long checkAll(Variable[] sources, Variable[] targets, long scale, long offset, long hash) {
        for (int i = 0; i < sources.length; i++) {
            check(targets[i].value, sources[i].value * scale + offset);
            hash = mix(hash, targets[i].value);
        }
        return hash;
    }

    static long projectionTest(int n, int round, long hash) {
        Planner planner = new Planner();
        Variable scale = new Variable(10);
        Variable offset = new Variable(1000);
        Variable[] sources = new Variable[n];
        Variable[] targets = new Variable[n];
        for (int i = 0; i < n; i++) {
            sources[i] = new Variable(i);
            targets[i] = new Variable(i);
            planner.add(new Stay(sources[i], NORMAL));
            planner.add(new Scale(sources[i], scale, offset, targets[i], REQUIRED));
        }
        Variable source = sources[n - 1];
        Variable target = targets[n - 1];
        change(planner, source, 17 + round);
        check(target.value, (17 + round) * 10 + 1000);
        hash = mix(hash, target.value);
        change(planner, target, 1050);
        check(source.value, 5);
        hash = mix(hash, source.value);
        change(planner, scale, 5);
        hash = checkAll(sources, targets, 5, 1000, hash);
        change(planner, offset, 2000);
        return checkAll(sources, targets, 5, 2000, hash);
    }

    public static void main(String[] args) {
        long chain = 0;
        long projection = 0;
        for (int round = 0; round < ROUNDS; round++) {
            chain = chainTest(SIZE, round, chain);
            projection = projectionTest(SIZE, round, projection);
        }
        System.out.println("chain " + chain);
        System.out.println("projection " + projection);
    }
}
