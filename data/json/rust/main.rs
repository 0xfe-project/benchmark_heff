// json: input.json parsed into a tree (a hand-written recursive-descent
// parser: Rust's std has no JSON), the tree walked (how many objects,
// arrays, numbers and their sum, strings and their bytes, booleans and
// nulls), then written back as minified JSON into a String, whose length
// is printed.
use std::fmt::Write;

enum Json { Null, Bool(bool), Int(i64), Float(f64), Str(String), Arr(Vec<Json>), Obj(Vec<(String, Json)>) }

struct Parser<'a> { s: &'a [u8], i: usize }

impl<'a> Parser<'a> {
    fn ws(&mut self) {
        while self.i < self.s.len() && matches!(self.s[self.i], b' ' | b'\n' | b'\t' | b'\r') { self.i += 1; }
    }

    fn hex4(&mut self) -> u32 {
        let h = std::str::from_utf8(&self.s[self.i..self.i + 4]).unwrap();
        self.i += 4;
        u32::from_str_radix(h, 16).expect("hex")
    }

    fn string(&mut self) -> String {
        let start = self.i;
        while self.s[self.i] != b'"' && self.s[self.i] != b'\\' { self.i += 1; }
        if self.s[self.i] == b'"' {
            self.i += 1;
            return String::from_utf8(self.s[start..self.i - 1].to_vec()).expect("utf-8");
        }
        let mut out: Vec<u8> = self.s[start..self.i].to_vec();
        loop {
            let c = self.s[self.i];
            self.i += 1;
            match c {
                b'"' => break,
                b'\\' => {
                    let e = self.s[self.i];
                    self.i += 1;
                    match e {
                        b'n' => out.push(b'\n'),
                        b't' => out.push(b'\t'),
                        b'r' => out.push(b'\r'),
                        b'b' => out.push(8),
                        b'f' => out.push(12),
                        b'u' => {
                            let mut cp = self.hex4();
                            if (0xD800..0xDC00).contains(&cp) && self.s[self.i] == b'\\' && self.s[self.i + 1] == b'u' {
                                self.i += 2;
                                cp = 0x10000 + ((cp - 0xD800) << 10) + (self.hex4() - 0xDC00);
                            }
                            let mut b = [0u8; 4];
                            out.extend_from_slice(char::from_u32(cp).unwrap_or('\u{FFFD}').encode_utf8(&mut b).as_bytes());
                        }
                        _ => out.push(e),
                    }
                }
                _ => out.push(c),
            }
        }
        String::from_utf8(out).expect("utf-8")
    }

    fn value(&mut self) -> Json {
        self.ws();
        match self.s[self.i] {
            b'{' => {
                self.i += 1;
                let mut fields = Vec::new();
                self.ws();
                if self.s[self.i] == b'}' { self.i += 1; return Json::Obj(fields); }
                loop {
                    self.ws();
                    assert_eq!(self.s[self.i], b'"', "key");
                    self.i += 1;
                    let k = self.string();
                    self.ws();
                    assert_eq!(self.s[self.i], b':', "colon");
                    self.i += 1;
                    fields.push((k, self.value()));
                    self.ws();
                    self.i += 1;
                    match self.s[self.i - 1] { b',' => continue, b'}' => return Json::Obj(fields), _ => panic!("object") }
                }
            }
            b'[' => {
                self.i += 1;
                let mut items = Vec::new();
                self.ws();
                if self.s[self.i] == b']' { self.i += 1; return Json::Arr(items); }
                loop {
                    items.push(self.value());
                    self.ws();
                    self.i += 1;
                    match self.s[self.i - 1] { b',' => continue, b']' => return Json::Arr(items), _ => panic!("array") }
                }
            }
            b'"' => { self.i += 1; Json::Str(self.string()) }
            b't' => { self.i += 4; Json::Bool(true) }
            b'f' => { self.i += 5; Json::Bool(false) }
            b'n' => { self.i += 4; Json::Null }
            _ => {
                let start = self.i;
                if self.s[self.i] == b'-' { self.i += 1; }
                while self.i < self.s.len() && self.s[self.i].is_ascii_digit() { self.i += 1; }
                let float = self.i < self.s.len() && matches!(self.s[self.i], b'.' | b'e' | b'E');
                if float {
                    while self.i < self.s.len() && matches!(self.s[self.i], b'0'..=b'9' | b'.' | b'e' | b'E' | b'+' | b'-') { self.i += 1; }
                }
                let t = std::str::from_utf8(&self.s[start..self.i]).unwrap();
                if float { Json::Float(t.parse().expect("number")) } else { Json::Int(t.parse().expect("number")) }
            }
        }
    }
}

#[derive(Default)]
struct Tally { objects: i64, arrays: i64, numbers: i64, sum: i64, strings: i64, bytes: i64, bools: i64, nulls: i64 }

fn walk(v: &Json, t: &mut Tally) {
    match v {
        Json::Null => t.nulls += 1,
        Json::Bool(_) => t.bools += 1,
        Json::Int(n) => { t.numbers += 1; t.sum += n; }
        Json::Float(f) => { t.numbers += 1; t.sum += *f as i64; }
        Json::Str(s) => { t.strings += 1; t.bytes += s.len() as i64; }
        Json::Arr(xs) => { t.arrays += 1; for x in xs { walk(x, t); } }
        Json::Obj(fs) => { t.objects += 1; for (_, x) in fs { walk(x, t); } }
    }
}

fn quoted(o: &mut String, s: &str) {
    o.push('"');
    for c in s.chars() {
        match c {
            '"' => o.push_str("\\\""),
            '\\' => o.push_str("\\\\"),
            '\n' => o.push_str("\\n"),
            '\t' => o.push_str("\\t"),
            '\r' => o.push_str("\\r"),
            c if (c as u32) < 0x20 => { write!(o, "\\u{:04x}", c as u32).unwrap(); }
            c => o.push(c),
        }
    }
    o.push('"');
}

fn emit(o: &mut String, v: &Json) {
    match v {
        Json::Null => o.push_str("null"),
        Json::Bool(b) => o.push_str(if *b { "true" } else { "false" }),
        Json::Int(n) => write!(o, "{}", n).unwrap(),
        Json::Float(f) => write!(o, "{}", f).unwrap(),
        Json::Str(s) => quoted(o, s),
        Json::Arr(xs) => {
            o.push('[');
            for (i, x) in xs.iter().enumerate() { if i > 0 { o.push(','); } emit(o, x); }
            o.push(']');
        }
        Json::Obj(fs) => {
            o.push('{');
            for (i, (k, x)) in fs.iter().enumerate() {
                if i > 0 { o.push(','); }
                quoted(o, k);
                o.push(':');
                emit(o, x);
            }
            o.push('}');
        }
    }
}

fn main() {
    let text = std::fs::read("input.json").unwrap_or_else(|_| { println!("no input.json"); std::process::exit(1) });
    let root = Parser { s: &text, i: 0 }.value();
    let mut t = Tally::default();
    walk(&root, &mut t);
    let mut out = String::new();
    emit(&mut out, &root);
    println!("objects {} arrays {} numbers {} sum {} strings {} bytes {} bools {} nulls {}\nlength {}",
        t.objects, t.arrays, t.numbers, t.sum, t.strings, t.bytes, t.bools, t.nulls, out.len());
}
