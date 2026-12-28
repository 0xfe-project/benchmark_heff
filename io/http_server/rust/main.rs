use std::io::{BufRead, BufReader, Write};
use std::net::{TcpListener, TcpStream};

const GREETING: &str = "Hello, World!";

struct Request {
    target: String,
    close: bool,
}

fn read_request(reader: &mut BufReader<TcpStream>, line: &mut String) -> std::io::Result<Option<Request>> {
    line.clear();
    if reader.read_line(line)? == 0 {
        return Ok(None);
    }
    let mut words = line.split_ascii_whitespace();
    let (Some("GET"), Some(target), Some("HTTP/1.1")) = (words.next(), words.next(), words.next()) else {
        return Ok(None);
    };
    let mut request = Request { target: target.to_string(), close: false };
    loop {
        line.clear();
        if reader.read_line(line)? == 0 {
            return Ok(None);
        }
        let header = line.trim_end();
        if header.is_empty() {
            return Ok(Some(request));
        }
        let Some((name, value)) = header.split_once(':') else {
            return Ok(None);
        };
        if name.eq_ignore_ascii_case("connection") && value.trim().eq_ignore_ascii_case("close") {
            request.close = true;
        }
    }
}

fn respond(stream: &mut TcpStream, status: &str, kind: &str, body: &str) -> std::io::Result<()> {
    let response = format!("HTTP/1.1 {status}\r\nContent-Type: {kind}\r\nContent-Length: {}\r\n\r\n{body}", body.len());
    stream.write_all(response.as_bytes())
}

fn main() -> std::io::Result<()> {
    let Some(port) = std::env::args().nth(1) else {
        println!("main PORT");
        std::process::exit(1);
    };
    let listener = TcpListener::bind(format!("127.0.0.1:{port}"))?;
    let (mut plaintext, mut json, mut bytes) = (0u64, 0u64, 0usize);
    let mut line = String::new();
    for stream in listener.incoming() {
        let stream = stream?;
        stream.set_nodelay(true)?;
        let mut reader = BufReader::new(stream);
        while let Ok(Some(request)) = read_request(&mut reader, &mut line) {
            let stream = reader.get_mut();
            if request.target == "/plaintext" {
                respond(stream, "200 OK", "text/plain", GREETING)?;
                plaintext += 1;
                bytes += GREETING.len();
            } else if let Some(id) = request.target.strip_prefix("/json/") {
                let id: u64 = id.parse().unwrap_or(0);
                let body = format!("{{\"id\":{id},\"message\":\"{GREETING}\"}}");
                respond(stream, "200 OK", "application/json", &body)?;
                json += 1;
                bytes += body.len();
            } else if request.target == "/quit" {
                println!("plaintext {plaintext} json {json} bytes {bytes}");
                return Ok(());
            } else {
                respond(stream, "404 Not Found", "text/plain", "not found")?;
            }
            if request.close {
                break;
            }
        }
    }
    Ok(())
}
