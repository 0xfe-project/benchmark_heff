// bigfile: read IN whole, sum its bytes and count newlines, write it to
// OUT, read OUT back and compare, remove OUT.  Foundation: Data(contentsOf:),
// Data.write(to:), FileManager.removeItem.  `main IN OUT`
import Foundation

let args = CommandLine.arguments
if args.count < 3 { print("main IN OUT"); exit(1) }
let inURL = URL(fileURLWithPath: args[1]), outURL = URL(fileURLWithPath: args[2])

guard let s = try? Data(contentsOf: inURL) else { print("cannot read \(args[1])"); exit(1) }
var sum = 0, nl = 0
s.withUnsafeBytes { (raw: UnsafeRawBufferPointer) in
  for b in raw {
    sum += Int(b)
    if b == 10 { nl += 1 }
  }
}
let wrote = (try? s.write(to: outURL)) != nil
let back = try? Data(contentsOf: outURL)
try? FileManager.default.removeItem(at: outURL)
if !wrote { print("cannot write \(args[2])"); exit(1) }
let copy = back == nil ? "unread" : back! == s ? "ok" : "differs"
print("bytes \(s.count) lines \(nl) sum \(sum) copy \(copy)")
