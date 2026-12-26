// lines: wc and grep at once, a line at a time: each line's words (runs of
// bytes other than space and tab), and whether "heff" is in it.  Lines come
// from a small buffered reader over FileHandle (64 KiB reads, each line
// handed out as a byte buffer, as bufio's ReadSlice).  `main FILE`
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

func containsHeff(_ l: UnsafeBufferPointer<UInt8>) -> Bool {
  if l.count < 4 { return false }
  for i in 0...(l.count - 4) where l[i] == 0x68 /* h */ {
    if l[i + 1] == 0x65 && l[i + 2] == 0x66 && l[i + 3] == 0x66 { return true }
  }
  return false
}

func main() {
  let args = CommandLine.arguments
  if args.count < 2 { print("main FILE"); exit(1) }
  guard let fh = FileHandle(forReadingAtPath: args[1]) else { print("cannot read \(args[1])"); exit(1) }
  var lines = 0, words = 0, bytes = 0, matches = 0
  LineReader(fh).forEachLine { line, newline in
    bytes += line.count
    if newline { lines += 1; bytes += 1 }
    var inw = false
    for c in line {
      if c == 0x20 || c == 0x09 {
        inw = false
      } else {
        if !inw { words += 1 }
        inw = true
      }
    }
    if containsHeff(line) { matches += 1 }
  }
  try? fh.close()
  print("lines \(lines) words \(words) bytes \(bytes) match \(matches)")
}

main()
