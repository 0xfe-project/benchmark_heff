// base64_sha256: input.bin (32 MiB) encoded to Base64 (standard alphabet,
// padded) and decoded back, the round trip compared, and the SHA-256 of
// the bytes and of their Base64 -- both written here (std has neither).
const B64: &[u8; 64] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

fn encode(s: &[u8]) -> Vec<u8> {
    let mut o = Vec::with_capacity(s.len().div_ceil(3) * 4);
    for c in s.chunks(3) {
        let v = (c[0] as u32) << 16 | (*c.get(1).unwrap_or(&0) as u32) << 8 | *c.get(2).unwrap_or(&0) as u32;
        o.push(B64[(v >> 18) as usize]);
        o.push(B64[(v >> 12 & 63) as usize]);
        o.push(if c.len() > 1 { B64[(v >> 6 & 63) as usize] } else { b'=' });
        o.push(if c.len() > 2 { B64[(v & 63) as usize] } else { b'=' });
    }
    o
}

fn decode(s: &[u8]) -> Vec<u8> {
    let mut val = [0u32; 256];
    for (i, &c) in B64.iter().enumerate() { val[c as usize] = i as u32; }
    let mut o = Vec::with_capacity(s.len() / 4 * 3);
    for c in s.chunks_exact(4) {
        let v = val[c[0] as usize] << 18 | val[c[1] as usize] << 12 | val[c[2] as usize] << 6 | val[c[3] as usize];
        o.push((v >> 16) as u8);
        if c[2] != b'=' { o.push((v >> 8) as u8); }
        if c[3] != b'=' { o.push(v as u8); }
    }
    o
}

const K: [u32; 64] = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be,
    0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa,
    0x5cb0a9dc, 0x76f988da, 0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967, 0x27b70a85,
    0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3,
    0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070, 0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f,
    0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];

fn block(h: &mut [u32; 8], p: &[u8]) {
    let mut w = [0u32; 64];
    for i in 0..16 { w[i] = u32::from_be_bytes([p[4 * i], p[4 * i + 1], p[4 * i + 2], p[4 * i + 3]]); }
    for i in 16..64 {
        let s0 = w[i - 15].rotate_right(7) ^ w[i - 15].rotate_right(18) ^ w[i - 15] >> 3;
        let s1 = w[i - 2].rotate_right(17) ^ w[i - 2].rotate_right(19) ^ w[i - 2] >> 10;
        w[i] = w[i - 16].wrapping_add(s0).wrapping_add(w[i - 7]).wrapping_add(s1);
    }
    let [mut a, mut b, mut c, mut d, mut e, mut f, mut g, mut hh] = *h;
    for i in 0..64 {
        let t1 = hh.wrapping_add(e.rotate_right(6) ^ e.rotate_right(11) ^ e.rotate_right(25)).wrapping_add((e & f) ^ (!e & g)).wrapping_add(K[i]).wrapping_add(w[i]);
        let t2 = (a.rotate_right(2) ^ a.rotate_right(13) ^ a.rotate_right(22)).wrapping_add((a & b) ^ (a & c) ^ (b & c));
        hh = g; g = f; f = e; e = d.wrapping_add(t1); d = c; c = b; b = a; a = t1.wrapping_add(t2);
    }
    for (x, y) in h.iter_mut().zip([a, b, c, d, e, f, g, hh]) { *x = x.wrapping_add(y); }
}

fn sha256(s: &[u8]) -> String {
    let mut h = [0x6a09e667u32, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19];
    let mut chunks = s.chunks_exact(64);
    for c in &mut chunks { block(&mut h, c); }
    let r = chunks.remainder();
    let mut last = r.to_vec();
    last.push(0x80);
    while last.len() % 64 != 56 { last.push(0); }
    last.extend_from_slice(&((s.len() as u64) * 8).to_be_bytes());
    for c in last.chunks_exact(64) { block(&mut h, c); }
    h.iter().map(|x| format!("{:08x}", x)).collect()
}

fn main() {
    let s = std::fs::read("input.bin").unwrap_or_else(|_| { println!("no input.bin"); std::process::exit(1) });
    let e = encode(&s);
    let d = decode(&e);
    println!("encoded {}\nroundtrip {}\nsha256 {}\nsha256 of base64 {}", e.len(), if d == s { "ok" } else { "differs" }, sha256(&s), sha256(&e));
}
