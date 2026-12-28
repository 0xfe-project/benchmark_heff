use std::io::{Read, Write};
use std::net::TcpStream;

const SIZE: usize = 64;
const CYCLE: usize = 95;

fn main() -> std::io::Result<()> {
    let args: Vec<String> = std::env::args().collect();
    if args.len() < 4 {
        println!("main HOST PORT ROUNDS");
        std::process::exit(1);
    }
    let rounds: usize = args[3].parse().unwrap();
    let pattern: Vec<u8> = (0..CYCLE + SIZE).map(|j| (32 + j % CYCLE) as u8).collect();
    let mut stream = TcpStream::connect(format!("{}:{}", args[1], args[2]))?;
    stream.set_nodelay(true)?;
    let mut reply = [0u8; SIZE];
    let (mut bytes, mut sum) = (0usize, 0u64);
    for i in 0..rounds {
        let start = i % CYCLE;
        stream.write_all(&pattern[start..start + SIZE])?;
        stream.read_exact(&mut reply)?;
        bytes += reply.len();
        sum += reply[i % SIZE] as u64;
    }
    println!("rounds {rounds} bytes {bytes} sum {sum}");
    Ok(())
}
