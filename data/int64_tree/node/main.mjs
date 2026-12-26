// int64_tree: an unbalanced binary search tree of signed 64-bit BigInt keys
// (wrapped by BigInt.asIntN), nodes as objects inserted into in place.
const COUNT = 1_000_000;

const next = (x) => BigInt.asIntN(64, x * 6364136223846793005n + 1442695040888963407n);

function insert(root, k) {
  if (root === null) return { l: null, r: null, k };
  let t = root;
  for (;;) {
    if (k < t.k) {
      if (t.l === null) { t.l = { l: null, r: null, k }; return root; }
      t = t.l;
    } else if (t.k < k) {
      if (t.r === null) { t.r = { l: null, r: null, k }; return root; }
      t = t.r;
    } else return root;
  }
}

function member(t, k) {
  while (t !== null) {
    if (k < t.k) t = t.l;
    else if (t.k < k) t = t.r;
    else return true;
  }
  return false;
}

function sum(acc, t) {
  while (t !== null) {
    acc = BigInt.asUintN(64, sum(acc, t.l) + t.k);
    t = t.r;
  }
  return acc;
}

function found(t, x) {
  let n = 0;
  for (let i = 0; i < COUNT; i++) {
    x = next(x);
    if (member(t, x)) n++;
  }
  return n;
}

let t = null;
let x = 1n;
for (let i = 0; i < COUNT; i++) {
  x = next(x);
  t = insert(t, x);
}
const hits = found(t, 1n) + found(t, 2n);
console.log(`check ${hits} ${BigInt.asIntN(64, sum(0n, t))}`);
