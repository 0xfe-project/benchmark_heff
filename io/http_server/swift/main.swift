#if canImport(Darwin)
import Darwin
let streamType = SOCK_STREAM
#else
import Glibc
let streamType = Int32(SOCK_STREAM.rawValue)
#endif

let greeting = "Hello, World!"

func check(_ ok: Bool, _ what: String) {
    if !ok {
        perror(what)
        exit(1)
    }
}

struct Request {
    let target: String
    let close: Bool
}

struct Connection {
    let fd: Int32
    var buffer = [UInt8](repeating: 0, count: 65536)
    var start = 0
    var end = 0

    init(fd: Int32) { self.fd = fd }

    mutating func fill() -> Bool {
        if start > 0 {
            buffer.replaceSubrange(0..<(end - start), with: Array(buffer[start..<end]))
            end -= start
            start = 0
        }
        let free = buffer.count - end
        let offset = end
        let n = buffer.withUnsafeMutableBytes { read(fd, $0.baseAddress! + offset, free) }
        if n <= 0 { return false }
        end += n
        return true
    }

    mutating func readLine() -> String? {
        var scanned = start
        while true {
            if let newline = buffer[scanned..<end].firstIndex(of: 10) {
                let stop = newline > start && buffer[newline - 1] == 13 ? newline - 1 : newline
                let line = String(decoding: buffer[start..<stop], as: UTF8.self)
                start = newline + 1
                return line
            }
            let pending = end - start
            if !fill() { return nil }
            scanned = start + pending
        }
    }

    mutating func readRequest() -> Request? {
        guard let first = readLine() else { return nil }
        let words = first.split(separator: " ")
        guard words.count == 3, words[0] == "GET", words[2] == "HTTP/1.1" else { return nil }
        var close = false
        while let line = readLine() {
            if line.isEmpty { return Request(target: String(words[1]), close: close) }
            let field = line.split(separator: ":", maxSplits: 1)
            guard field.count == 2 else { return nil }
            if field[0].lowercased() == "connection" && field[1].drop(while: { $0 == " " }).lowercased() == "close" {
                close = true
            }
        }
        return nil
    }

    func respond(_ status: String, _ type: String, _ body: String) {
        var response = "HTTP/1.1 \(status)\r\nContent-Type: \(type)\r\nContent-Length: \(body.utf8.count)\r\n\r\n\(body)"
        let sent = response.withUTF8 { write(fd, $0.baseAddress!, $0.count) }
        check(sent == response.utf8.count, "write")
    }
}

func listening(port: UInt16) -> Int32 {
    let fd = socket(AF_INET, streamType, 0)
    check(fd >= 0, "socket")
    var on: Int32 = 1
    setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &on, socklen_t(MemoryLayout<Int32>.size))
    var address = sockaddr_in()
    address.sin_family = sa_family_t(AF_INET)
    address.sin_port = port.bigEndian
    inet_pton(AF_INET, "127.0.0.1", &address.sin_addr)
    let status = withUnsafePointer(to: &address) {
        $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
            bind(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
        }
    }
    check(status == 0, "bind")
    check(listen(fd, 128) == 0, "listen")
    return fd
}

func serve(port: UInt16) {
    let listener = listening(port: port)
    var plaintext = 0
    var json = 0
    var bytes = 0
    while true {
        let fd = accept(listener, nil, nil)
        check(fd >= 0, "accept")
        var on: Int32 = 1
        setsockopt(fd, Int32(IPPROTO_TCP), TCP_NODELAY, &on, socklen_t(MemoryLayout<Int32>.size))
        var connection = Connection(fd: fd)
        while let request = connection.readRequest() {
            if request.target == "/plaintext" {
                connection.respond("200 OK", "text/plain", greeting)
                plaintext += 1
                bytes += greeting.utf8.count
            } else if request.target.hasPrefix("/json/") {
                let body = "{\"id\":\(Int(request.target.dropFirst(6)) ?? 0),\"message\":\"\(greeting)\"}"
                connection.respond("200 OK", "application/json", body)
                json += 1
                bytes += body.utf8.count
            } else if request.target == "/quit" {
                print("plaintext \(plaintext) json \(json) bytes \(bytes)")
                return
            } else {
                connection.respond("404 Not Found", "text/plain", "not found")
            }
            if request.close { break }
        }
        close(fd)
    }
}

let arguments = CommandLine.arguments
if arguments.count < 2 {
    print("main PORT")
    exit(1)
}
serve(port: UInt16(arguments[1])!)
