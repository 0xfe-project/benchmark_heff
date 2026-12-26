// regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
// headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
// matches counted, then the five IUB substitutions made one after another;
// prints the counts and the three lengths.  Rust's std has no regex: a
// small backtracking matcher of the syntax these patterns use (bytes,
// classes [..] and [^..], \x, `*`, and | between whole alternatives),
// leftmost-first as Perl's.

enum Atom { Byte(u8), Class(bool, [bool; 256]) }

struct Piece { atom: Atom, star: bool }

struct Regex { branches: Vec<Vec<Piece>> }

impl Atom {
    fn matches(&self, c: u8) -> bool {
        match self {
            Atom::Byte(b) => *b == c,
            Atom::Class(neg, set) => set[c as usize] != *neg,
        }
    }
}

impl Regex {
    fn new(pat: &str) -> Regex {
        let p = pat.as_bytes();
        let mut branches = vec![Vec::new()];
        let mut i = 0;
        while i < p.len() {
            let atom = match p[i] {
                b'|' => { branches.push(Vec::new()); i += 1; continue; }
                b'\\' => { i += 2; Atom::Byte(p[i - 1]) }
                b'[' => {
                    i += 1;
                    let neg = p[i] == b'^';
                    if neg { i += 1; }
                    let mut set = [false; 256];
                    while p[i] != b']' { set[p[i] as usize] = true; i += 1; }
                    i += 1;
                    Atom::Class(neg, set)
                }
                c => { i += 1; Atom::Byte(c) }
            };
            let star = i < p.len() && p[i] == b'*';
            if star { i += 1; }
            branches.last_mut().unwrap().push(Piece { atom, star });
        }
        Regex { branches }
    }

    fn seq(pieces: &[Piece], s: &[u8], i: usize) -> Option<usize> {
        let Some(p) = pieces.first() else { return Some(i) };
        if p.star {
            let mut n = 0;
            while i + n < s.len() && p.atom.matches(s[i + n]) { n += 1; }
            (0..=n).rev().find_map(|k| Regex::seq(&pieces[1..], s, i + k))
        } else if i < s.len() && p.atom.matches(s[i]) {
            Regex::seq(&pieces[1..], s, i + 1)
        } else {
            None
        }
    }

    // (where a match from i ends, the first alternative's first)
    fn at(&self, s: &[u8], i: usize) -> Option<usize> {
        self.branches.iter().find_map(|b| Regex::seq(b, s, i))
    }

    fn count(&self, s: &[u8]) -> usize {
        let (mut i, mut c) = (0, 0);
        while i < s.len() {
            match self.at(s, i) {
                Some(e) if e > i => { c += 1; i = e; }
                _ => i += 1,
            }
        }
        c
    }

    fn replace(&self, s: &[u8], with: &[u8]) -> Vec<u8> {
        let mut out = Vec::with_capacity(s.len());
        let mut i = 0;
        while i < s.len() {
            match self.at(s, i) {
                Some(e) if e > i => { out.extend_from_slice(with); i = e; }
                _ => { out.push(s[i]); i += 1; }
            }
        }
        out
    }
}

const VARIANTS: [&str; 9] = [
    "agggtaaa|tttaccct", "[cgt]gggtaaa|tttaccc[acg]", "a[act]ggtaaa|tttacc[agt]t",
    "ag[act]gtaaa|tttac[agt]ct", "agg[act]taaa|ttta[agt]cct", "aggg[acg]aaa|ttt[cgt]ccct",
    "agggt[cgt]aa|tt[acg]accct", "agggta[cgt]a|t[acg]taccct", "agggtaa[cgt]|[acg]ttaccct",
];
const SUBST: [(&str, &str); 5] = [("tHa[Nt]", "<4>"), ("aND|caN|Ha[DS]|WaS", "<3>"), ("a[NSt]|BY", "<2>"), ("<[^>]*>", "|"), ("\\|[^|][^|]*\\|", "-")];

fn main() {
    let text = std::fs::read("input.txt").unwrap_or_else(|_| { println!("no input.txt"); std::process::exit(1) });
    let seq = Regex::new(">[^\n]*\n|\n").replace(&text, b"");
    let mut out = String::new();
    for v in VARIANTS {
        out += &format!("{} {}\n", v, Regex::new(v).count(&seq));
    }
    let s = SUBST.iter().fold(seq.clone(), |s, (p, r)| Regex::new(p).replace(&s, r.as_bytes()));
    print!("{}\n{}\n{}\n{}\n", out, text.len(), seq.len(), s.len());
}
