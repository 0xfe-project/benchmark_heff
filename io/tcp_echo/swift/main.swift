#if canImport(Darwin)
import Darwin
let streamType = SOCK_STREAM
#else
import Glibc
let streamType = Int32(SOCK_STREAM.rawValue)
#endif

let size = 64
let cycle = 95

func check(_ ok: Bool, _ what: String) {
    if !ok {
        perror(what)
        exit(1)
    }
}

func connected(host: String, port: UInt16) -> Int32 {
    let fd = socket(AF_INET, streamType, 0)
    check(fd >= 0, "socket")
    var on: Int32 = 1
    setsockopt(fd, Int32(IPPROTO_TCP), TCP_NODELAY, &on, socklen_t(MemoryLayout<Int32>.size))
    var address = sockaddr_in()
    address.sin_family = sa_family_t(AF_INET)
    address.sin_port = port.bigEndian
    inet_pton(AF_INET, host, &address.sin_addr)
    let status = withUnsafePointer(to: &address) {
        $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
            connect(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
        }
    }
    check(status == 0, "connect")
    return fd
}

func run(host: String, port: UInt16, rounds: Int) {
    let pattern = (0..<cycle + size).map { UInt8(32 + $0 % cycle) }
    var reply = [UInt8](repeating: 0, count: size)
    let fd = connected(host: host, port: port)
    var bytes = 0
    var sum = 0
    for i in 0..<rounds {
        let sent = pattern.withUnsafeBytes { write(fd, $0.baseAddress! + i % cycle, size) }
        check(sent == size, "write")
        var have = 0
        while have < size {
            let n = reply.withUnsafeMutableBytes { read(fd, $0.baseAddress! + have, size - have) }
            check(n > 0, "read")
            have += n
        }
        bytes += have
        sum += Int(reply[i % size])
    }
    close(fd)
    print("rounds \(rounds) bytes \(bytes) sum \(sum)")
}

let arguments = CommandLine.arguments
if arguments.count < 4 {
    print("main HOST PORT ROUNDS")
    exit(1)
}
run(host: arguments[1], port: UInt16(arguments[2])!, rounds: Int(arguments[3])!)
