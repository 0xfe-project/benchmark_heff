// binary_trees: a tree is a {l, r} object, a leaf {l: null, r: null}; the
// garbage left to V8's GC.
const MAXDEPTH = 18;

function make(d) {
  return d === 0 ? { l: null, r: null } : { l: make(d - 1), r: make(d - 1) };
}

function check(t) {
  return t.l === null ? 1 : 1 + check(t.l) + check(t.r);
}

const max = MAXDEPTH;
const out = [];
out.push(`stretch tree of depth ${max + 1}\t check: ${check(make(max + 1))}`);
const longlived = make(max);
for (let d = 4; d <= max; d += 2) {
  const iters = 1 << (max - d + 4);
  let c = 0;
  for (let i = 0; i < iters; i++) c += check(make(d));
  out.push(`${iters}\t trees of depth ${d}\t check: ${c}`);
}
out.push(`long lived tree of depth ${max}\t check: ${check(longlived)}`);
console.log(out.join("\n"));
