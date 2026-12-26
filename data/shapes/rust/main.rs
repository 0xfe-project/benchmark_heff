// shapes: a Vec of enums, measured and rescaled in place (iter_mut).
const COUNT: usize = 1000;
const PASSES: usize = 100000;
const PI: f64 = 3.141592653589793;

enum Shape { Circle(f64), Rect(f64, f64), Tri(f64, f64, f64) }

fn area(s: &Shape) -> f64 {
    match *s {
        Shape::Circle(r) => PI * r * r,
        Shape::Rect(w, h) => w * h,
        Shape::Tri(a, b, c) => {
            let s = (a + b + c) * 0.5;
            (s * (s - a) * (s - b) * (s - c)).sqrt()
        }
    }
}

fn perimeter(s: &Shape) -> f64 {
    match *s {
        Shape::Circle(r) => 2.0 * PI * r,
        Shape::Rect(w, h) => 2.0 * (w + h),
        Shape::Tri(a, b, c) => a + b + c,
    }
}

fn scale(s: &mut Shape, f: f64) {
    match s {
        Shape::Circle(r) => *r *= f,
        Shape::Rect(w, h) => { *w *= f; *h *= f; }
        Shape::Tri(a, b, c) => { *a *= f; *b *= f; *c *= f; }
    }
}

fn main() {
    let mut ss: Vec<Shape> = (0..COUNT)
        .map(|k| {
            if k % 3 == 0 { Shape::Circle(1.0 + (k % 17) as f64 * 0.25) }
            else if k % 3 == 1 { Shape::Rect(1.0 + (k % 13) as f64 * 0.5, 2.0 + (k % 7) as f64 * 0.25) }
            else { let t = (k % 5) as f64 * 0.5; Shape::Tri(3.0 + t, 4.0 + t, 5.0 + t) }
        })
        .collect();
    let mut acc = 0.0f64;
    for p in 0..PASSES {
        for s in ss.iter() {
            acc = acc + area(s);
            acc = acc + perimeter(s);
        }
        let f = if p % 2 == 0 { 1.25 } else { 0.8 };
        for s in ss.iter_mut() { scale(s, f); }
    }
    println!("check {}", acc.floor() as i64);
}
