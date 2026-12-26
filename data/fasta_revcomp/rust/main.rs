// fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
// ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
// against cumulative probabilities, lines of 60), then its
// reverse-complement (each record's sequence reversed and complemented,
// lines of 60); prints each text's length and Adler-32 (written here: std
// has none).
const N: usize = 1000000;

const ALU: &[u8] = b"GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA";
const IUB: [(u8, f64); 15] = [(b'a', 0.27), (b'c', 0.12), (b'g', 0.12), (b't', 0.27), (b'B', 0.02), (b'D', 0.02), (b'H', 0.02), (b'K', 0.02),
    (b'M', 0.02), (b'N', 0.02), (b'R', 0.02), (b'S', 0.02), (b'V', 0.02), (b'W', 0.02), (b'Y', 0.02)];
const HOMO: [(u8, f64); 4] = [(b'a', 0.3029549426680), (b'c', 0.1979883004921), (b'g', 0.1975473066391), (b't', 0.3015094502008)];

struct Rng(u32);

impl Rng {
    fn next(&mut self) -> f64 {
        self.0 = (self.0 * 3877 + 29573) % 139968;
        self.0 as f64 / 139968.0
    }
}

fn repeat(o: &mut Vec<u8>, header: &str, src: &[u8], count: usize) {
    o.extend_from_slice(header.as_bytes());
    let mut i = 0;
    while i < count {
        let k = 60.min(count - i);
        o.extend((i..i + k).map(|j| src[j % src.len()]));
        o.push(b'\n');
        i += k;
    }
}

fn randomly(o: &mut Vec<u8>, rng: &mut Rng, header: &str, t: &[(u8, f64)], count: usize) {
    o.extend_from_slice(header.as_bytes());
    let mut p = 0.0;
    let cum: Vec<f64> = t.iter().map(|&(_, q)| { p += q; p }).collect();
    let mut i = 0;
    while i < count {
        let k = 60.min(count - i);
        for _ in 0..k {
            let r = rng.next();
            let j = cum[..t.len() - 1].iter().position(|&c| r < c).unwrap_or(t.len() - 1);
            o.push(t[j].0);
        }
        o.push(b'\n');
        i += k;
    }
}

fn adler32(s: &[u8]) -> u32 {
    let (mut a, mut b) = (1u32, 0u32);
    for &c in s {
        a = (a + c as u32) % 65521;
        b = (b + a) % 65521;
    }
    b << 16 | a
}

fn revcomp(s: &[u8]) -> Vec<u8> {
    let mut comp: [u8; 256] = std::array::from_fn(|c| c as u8);
    for (&f, &t) in b"ACBDGHKMNSRUTWVYacbdghkmnsrutwvy".iter().zip(b"TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR") {
        comp[f as usize] = t;
    }
    let mut o = Vec::with_capacity(s.len());
    let mut seq = Vec::new();
    let mut lines = s.split_inclusive(|&c| c == b'\n').peekable();
    while let Some(header) = lines.next() {
        o.extend_from_slice(header);
        seq.clear();
        while let Some(l) = lines.next_if(|l| l[0] != b'>') {
            seq.extend_from_slice(&l[..l.len() - 1]);
        }
        for chunk in seq.rchunks(60) {
            o.extend(chunk.iter().rev().map(|&c| comp[c as usize]));
            o.push(b'\n');
        }
    }
    o
}

fn main() {
    let mut f = Vec::new();
    let mut rng = Rng(42);
    repeat(&mut f, ">ONE Homo sapiens alu\n", ALU, 2 * N);
    randomly(&mut f, &mut rng, ">TWO IUB ambiguity codes\n", &IUB, 3 * N);
    randomly(&mut f, &mut rng, ">THREE Homo sapiens frequency\n", &HOMO, 5 * N);
    let r = revcomp(&f);
    println!("fasta {} {}\nrevcomp {} {}", f.len(), adler32(&f), r.len(), adler32(&r));
}
