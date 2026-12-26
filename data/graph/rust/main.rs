// graph: a random directed graph of 1M nodes and 5M weighted edges (u, v,
// w drawn from MINSTD, x = x * 48271 % 2147483647 from 42: u and v x % V,
// w x % 100 + 1; adjacency Vecs in that order), a breadth-first search
// from node 0 (a VecDeque) and Dijkstra's shortest paths from node 0
// (BinaryHeap of Reverse, stale entries skipped).  Prints for each how
// many nodes it reached, the sum and the largest of their depths or
// distances.
use std::cmp::Reverse;
use std::collections::{BinaryHeap, VecDeque};

const V: usize = 1000000;
const E: usize = 5000000;

fn main() {
    let mut adj: Vec<Vec<(u32, u32)>> = vec![Vec::new(); V];
    let mut x: u64 = 42;
    let mut next = || { x = x * 48271 % 2147483647; x };
    for _ in 0..E {
        let u = (next() % V as u64) as usize;
        let v = (next() % V as u64) as u32;
        let w = (next() % 100 + 1) as u32;
        adj[u].push((v, w));
    }
    let mut depth = vec![-1i64; V];
    depth[0] = 0;
    let mut q = VecDeque::from([0usize]);
    while let Some(u) = q.pop_front() {
        for &(v, _) in &adj[u] {
            if depth[v as usize] < 0 {
                depth[v as usize] = depth[u] + 1;
                q.push_back(v as usize);
            }
        }
    }
    let r: Vec<i64> = depth.iter().copied().filter(|&d| d >= 0).collect();
    println!("bfs reached {} depthsum {} maxdepth {}", r.len(), r.iter().sum::<i64>(), r.iter().max().unwrap());
    let mut dist = vec![u64::MAX; V];
    dist[0] = 0;
    let mut heap = BinaryHeap::from([Reverse((0u64, 0u32))]);
    while let Some(Reverse((d, u))) = heap.pop() {
        if d > dist[u as usize] { continue; }
        for &(v, w) in &adj[u as usize] {
            let nd = d + w as u64;
            if nd < dist[v as usize] {
                dist[v as usize] = nd;
                heap.push(Reverse((nd, v)));
            }
        }
    }
    let r: Vec<u64> = dist.iter().copied().filter(|&d| d != u64::MAX).collect();
    println!("dijkstra reached {} distsum {} maxdist {}", r.len(), r.iter().sum::<u64>(), r.iter().max().unwrap());
}
