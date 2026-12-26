// smallfiles: N small files made in DIR (file i: "file i\n", i % 50 + 1
// times), the directory listed (sorted), each read back, each removed,
// and DIR removed.  `main DIR N`.
use std::fs;
use std::path::Path;

fn main() {
    let a: Vec<String> = std::env::args().collect();
    if a.len() < 3 {
        println!("main DIR N");
        std::process::exit(1);
    }
    let dir = Path::new(&a[1]);
    let n: usize = a[2].parse().unwrap();
    let _ = fs::create_dir_all(dir);
    let mut written = 0;
    for i in 0..n {
        let content = format!("file {}\n", i).repeat(i % 50 + 1);
        if fs::write(dir.join(format!("f{}.txt", i)), content).is_ok() { written += 1; }
    }
    let mut names: Vec<_> = fs::read_dir(dir).unwrap().map(|e| e.unwrap().file_name()).collect();
    names.sort();
    let mut bytes = 0;
    for name in &names {
        if let Ok(b) = fs::read(dir.join(name)) { bytes += b.len(); }
    }
    let mut removed = 0;
    for name in &names {
        if fs::remove_file(dir.join(name)).is_ok() { removed += 1; }
    }
    let _ = fs::remove_dir(dir);
    println!("files {} listed {} bytes {} removed {}", written, names.len(), bytes, removed);
}
