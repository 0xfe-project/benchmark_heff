// smallfiles: N small files made in DIR (file i: "file i\n", i % 50 + 1
// times), the directory listed (sorted), each read back, each removed,
// and DIR removed.  Foundation: FileManager and Data.  `main DIR N`
import Foundation

let args = CommandLine.arguments
if args.count < 3 { print("main DIR N"); exit(1) }
let dir = URL(fileURLWithPath: args[1], isDirectory: true)
let n = Int(args[2])!
let fm = FileManager.default
try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
var written = 0
for i in 0..<n {
  let content = String(repeating: "file \(i)\n", count: i % 50 + 1)
  if (try? Data(content.utf8).write(to: dir.appendingPathComponent("f\(i).txt"))) != nil { written += 1 }
}
let names = ((try? fm.contentsOfDirectory(atPath: dir.path)) ?? []).sorted()
var bytes = 0
for name in names {
  if let d = try? Data(contentsOf: dir.appendingPathComponent(name)) { bytes += d.count }
}
var removed = 0
for name in names {
  if (try? fm.removeItem(at: dir.appendingPathComponent(name))) != nil { removed += 1 }
}
try? fm.removeItem(at: dir)
print("files \(written) listed \(names.count) bytes \(bytes) removed \(removed)")
