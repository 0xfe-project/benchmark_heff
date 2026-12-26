// pipe: stdin to stdout, a line at a time: each line as "N\tLINE\n", N its
// number from 1, LINE with a-z made A-Z.  Lines from a small buffered
// reader over FileHandle.standardInput (64 KiB reads), output gathered in a
// [UInt8] and written to FileHandle.standardOutput 64 KiB at a time.
import Foundation

final class LineReader {
  private let handle: FileHandle
  private var carry: [UInt8] = []  // a line cut by the end of a read

  init(_ handle: FileHandle) { self.handle = handle }

  // body(line without its "\n", whether it had one), for each line
  func forEachLine(_ body: (UnsafeBufferPointer<UInt8>, Bool) -> Void) {
    while let chunk = try? handle.read(upToCount: 1 << 16), !chunk.isEmpty {
      chunk.withUnsafeBytes { (raw: UnsafeRawBufferPointer) in
        let p = raw.bindMemory(to: UInt8.self)
        var s = 0
        while s < p.count {
          guard let e = p[s...].firstIndex(of: 10) else {
            carry.append(contentsOf: p[s...])
            return
          }
          if carry.isEmpty {
            body(UnsafeBufferPointer(rebasing: p[s..<e]), true)
          } else {
            carry.append(contentsOf: p[s..<e])
            carry.withUnsafeBufferPointer { body($0, true) }
            carry.removeAll(keepingCapacity: true)
          }
          s = e + 1
        }
      }
    }
    if !carry.isEmpty { carry.withUnsafeBufferPointer { body($0, false) } }
  }
}

func main() {
  let stdout = FileHandle.standardOutput
  var out: [UInt8] = []
  out.reserveCapacity(1 << 17)
  var no = 0
  LineReader(FileHandle.standardInput).forEachLine { line, _ in
    no += 1
    out.append(contentsOf: String(no).utf8)
    out.append(0x09)
    for c in line { out.append(c >= 0x61 && c <= 0x7A ? c - 32 : c) }
    out.append(0x0A)
    if out.count >= 1 << 16 {
      stdout.write(Data(out))
      out.removeAll(keepingCapacity: true)
    }
  }
  if !out.isEmpty { stdout.write(Data(out)) }
}

main()
