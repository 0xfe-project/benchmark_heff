package main

import "fmt"

const (
	size    = 1000
	rounds  = 1000
	modulus = 1000003
)

type Strength int

const (
	Required Strength = iota
	StrongPreferred
	Preferred
	StrongDefault
	Normal
	WeakDefault
	Weakest
)

func (s Strength) stronger(t Strength) bool { return s < t }

type Direction int

const (
	None Direction = iota
	Forward
	Backward
)

type Variable struct {
	value        int
	constraints  []Constraint
	determinedBy Constraint
	mark         int
	walk         Strength
	stay         bool
}

func newVariable(value int) *Variable {
	return &Variable{value: value, walk: Weakest, stay: true}
}

func (v *Variable) attach(c Constraint) { v.constraints = append(v.constraints, c) }

func (v *Variable) detach(c Constraint) {
	i := len(v.constraints) - 1
	for v.constraints[i] != c {
		i--
	}
	v.constraints = append(v.constraints[:i], v.constraints[i+1:]...)
}

func (v *Variable) appendConsumers(todo []Constraint) []Constraint {
	for i := len(v.constraints) - 1; i >= 0; i-- {
		if c := v.constraints[i]; c != v.determinedBy && c.isSatisfied() {
			todo = append(todo, c)
		}
	}
	return todo
}

type Constraint interface {
	strengthOf() Strength
	connect()
	disconnect()
	isSatisfied() bool
	markUnsatisfied()
	chooseMethod(mark int)
	markInputs(mark int)
	inputsKnown(mark int) bool
	output() *Variable
	recalculate()
	execute()
	isInput() bool
}

type unary struct {
	strength  Strength
	out       *Variable
	satisfied bool
}

func (c *unary) strengthOf() Strength      { return c.strength }
func (c *unary) isSatisfied() bool         { return c.satisfied }
func (c *unary) markUnsatisfied()          { c.satisfied = false }
func (c *unary) markInputs(mark int)       {}
func (c *unary) inputsKnown(mark int) bool { return true }
func (c *unary) output() *Variable         { return c.out }
func (c *unary) execute()                  {}

func (c *unary) chooseMethod(mark int) {
	c.satisfied = c.out.mark != mark && c.strength.stronger(c.out.walk)
}

type Stay struct{ unary }

func (c *Stay) connect()      { c.out.attach(c); c.satisfied = false }
func (c *Stay) disconnect()   { c.out.detach(c); c.satisfied = false }
func (c *Stay) isInput() bool { return false }
func (c *Stay) recalculate()  { c.out.walk, c.out.stay = c.strength, true }

type Edit struct{ unary }

func (c *Edit) connect()      { c.out.attach(c); c.satisfied = false }
func (c *Edit) disconnect()   { c.out.detach(c); c.satisfied = false }
func (c *Edit) isInput() bool { return true }
func (c *Edit) recalculate()  { c.out.walk, c.out.stay = c.strength, false }

type binary struct {
	strength      Strength
	first, second *Variable
	direction     Direction
}

func (c *binary) strengthOf() Strength { return c.strength }
func (c *binary) isSatisfied() bool    { return c.direction != None }
func (c *binary) markUnsatisfied()     { c.direction = None }
func (c *binary) isInput() bool        { return false }
func (c *binary) markInputs(mark int)  { c.input().mark = mark }

func (c *binary) input() *Variable {
	if c.direction == Forward {
		return c.first
	}
	return c.second
}

func (c *binary) output() *Variable {
	if c.direction == Forward {
		return c.second
	}
	return c.first
}

func (c *binary) towards(wanted Direction, target *Variable) Direction {
	if c.strength.stronger(target.walk) {
		return wanted
	}
	return None
}

func (c *binary) chooseMethod(mark int) {
	switch {
	case c.first.mark == mark && c.second.mark == mark:
		c.direction = None
	case c.first.mark == mark:
		c.direction = c.towards(Forward, c.second)
	case c.second.mark == mark || c.second.walk.stronger(c.first.walk):
		c.direction = c.towards(Backward, c.first)
	default:
		c.direction = c.towards(Forward, c.second)
	}
}

func (c *binary) inputsKnown(mark int) bool {
	in := c.input()
	return in.mark == mark || in.stay || in.determinedBy == nil
}

type Equality struct{ binary }

func (c *Equality) connect() {
	c.first.attach(c)
	c.second.attach(c)
	c.direction = None
}

func (c *Equality) disconnect() {
	c.first.detach(c)
	c.second.detach(c)
	c.direction = None
}

func (c *Equality) execute() { c.output().value = c.input().value }

func (c *Equality) recalculate() {
	in, out := c.input(), c.output()
	out.walk = max(c.strength, in.walk)
	out.stay = in.stay
	if out.stay {
		c.execute()
	}
}

type Scale struct {
	binary
	scale, offset *Variable
}

func (c *Scale) connect() {
	c.first.attach(c)
	c.second.attach(c)
	c.scale.attach(c)
	c.offset.attach(c)
	c.direction = None
}

func (c *Scale) disconnect() {
	c.first.detach(c)
	c.second.detach(c)
	c.scale.detach(c)
	c.offset.detach(c)
	c.direction = None
}

func (c *Scale) markInputs(mark int) {
	c.binary.markInputs(mark)
	c.scale.mark = mark
	c.offset.mark = mark
}

func (c *Scale) execute() {
	if c.direction == Forward {
		c.second.value = c.first.value*c.scale.value + c.offset.value
	} else {
		c.first.value = (c.second.value - c.offset.value) / c.scale.value
	}
}

func (c *Scale) recalculate() {
	in, out := c.input(), c.output()
	out.walk = max(c.strength, in.walk)
	out.stay = in.stay && c.scale.stay && c.offset.stay
	if out.stay {
		c.execute()
	}
}

type Planner struct{ mark int }

func (p *Planner) nextMark() int {
	p.mark++
	return p.mark
}

func (p *Planner) add(c Constraint) {
	c.connect()
	p.incrementalAdd(c)
}

func (p *Planner) destroy(c Constraint) {
	if !c.isSatisfied() {
		c.disconnect()
		return
	}
	out := c.output()
	c.disconnect()
	unsatisfied := removePropagateFrom(out)
	for s := Required; s < Weakest; s++ {
		for i := len(unsatisfied) - 1; i >= 0; i-- {
			if unsatisfied[i].strengthOf() == s {
				p.incrementalAdd(unsatisfied[i])
			}
		}
	}
}

func (p *Planner) incrementalAdd(c Constraint) {
	mark := p.nextMark()
	for c != nil {
		c = satisfy(c, mark)
	}
}

func satisfy(c Constraint, mark int) Constraint {
	c.chooseMethod(mark)
	if !c.isSatisfied() {
		if c.strengthOf() == Required {
			panic("could not satisfy a required constraint")
		}
		return nil
	}
	c.markInputs(mark)
	out := c.output()
	overridden := out.determinedBy
	if overridden != nil {
		overridden.markUnsatisfied()
	}
	out.determinedBy = c
	addPropagate(c, mark)
	out.mark = mark
	return overridden
}

func addPropagate(c Constraint, mark int) {
	todo := []Constraint{c}
	for len(todo) > 0 {
		d := todo[len(todo)-1]
		todo = todo[:len(todo)-1]
		out := d.output()
		if out.mark == mark {
			panic("cycle encountered")
		}
		d.recalculate()
		todo = out.appendConsumers(todo)
	}
}

func removePropagateFrom(out *Variable) []Constraint {
	var unsatisfied, todo []Constraint
	out.determinedBy = nil
	out.walk = Weakest
	out.stay = true
	v := out
	for {
		for i := len(v.constraints) - 1; i >= 0; i-- {
			if !v.constraints[i].isSatisfied() {
				unsatisfied = append(unsatisfied, v.constraints[i])
			}
		}
		todo = v.appendConsumers(todo)
		if len(todo) == 0 {
			return unsatisfied
		}
		c := todo[len(todo)-1]
		todo = todo[:len(todo)-1]
		c.recalculate()
		v = c.output()
	}
}

func (p *Planner) extractPlan(edit Constraint) []Constraint {
	var plan, todo []Constraint
	mark := p.nextMark()
	if edit.isInput() && edit.isSatisfied() {
		todo = append(todo, edit)
	}
	for len(todo) > 0 {
		c := todo[len(todo)-1]
		todo = todo[:len(todo)-1]
		out := c.output()
		if out.mark != mark && c.inputsKnown(mark) {
			plan = append(plan, c)
			out.mark = mark
			todo = out.appendConsumers(todo)
		}
	}
	return plan
}

func execute(plan []Constraint) {
	for _, c := range plan {
		c.execute()
	}
}

func check(actual, expected int) {
	if actual != expected {
		panic(fmt.Sprintf("expected %d, got %d", expected, actual))
	}
}

func mix(hash, value int) int { return (hash*31 + value) % modulus }

func chainTest(n, round, hash int) int {
	planner := &Planner{}
	variables := make([]*Variable, n+1)
	for i := range variables {
		variables[i] = newVariable(0)
	}
	for i := range n {
		planner.add(&Equality{binary{strength: Required, first: variables[i], second: variables[i+1]}})
	}
	first, last := variables[0], variables[n]
	planner.add(&Stay{unary{strength: StrongDefault, out: last}})
	edit := &Edit{unary{strength: Preferred, out: first}}
	planner.add(edit)
	plan := planner.extractPlan(edit)
	for i := range 100 {
		first.value = i + round
		execute(plan)
		check(last.value, i+round)
		hash = mix(hash, last.value)
	}
	planner.destroy(edit)
	return hash
}

func (p *Planner) change(v *Variable, value int) {
	edit := &Edit{unary{strength: Preferred, out: v}}
	p.add(edit)
	plan := p.extractPlan(edit)
	for range 10 {
		v.value = value
		execute(plan)
	}
	p.destroy(edit)
}

func checkAll(sources, targets []*Variable, scale, offset, hash int) int {
	for i, source := range sources {
		check(targets[i].value, source.value*scale+offset)
		hash = mix(hash, targets[i].value)
	}
	return hash
}

func projectionTest(n, round, hash int) int {
	planner := &Planner{}
	scale, offset := newVariable(10), newVariable(1000)
	sources, targets := make([]*Variable, n), make([]*Variable, n)
	for i := range n {
		sources[i], targets[i] = newVariable(i), newVariable(i)
		planner.add(&Stay{unary{strength: Normal, out: sources[i]}})
		planner.add(&Scale{binary{strength: Required, first: sources[i], second: targets[i]}, scale, offset})
	}
	source, target := sources[n-1], targets[n-1]
	planner.change(source, 17+round)
	check(target.value, (17+round)*10+1000)
	hash = mix(hash, target.value)
	planner.change(target, 1050)
	check(source.value, 5)
	hash = mix(hash, source.value)
	planner.change(scale, 5)
	hash = checkAll(sources, targets, 5, 1000, hash)
	planner.change(offset, 2000)
	return checkAll(sources, targets, 5, 2000, hash)
}

func main() {
	chain, projection := 0, 0
	for round := range rounds {
		chain = chainTest(size, round, chain)
		projection = projectionTest(size, round, projection)
	}
	fmt.Printf("chain %d\nprojection %d\n", chain, projection)
}
