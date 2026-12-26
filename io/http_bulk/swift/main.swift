// http_bulk: M GETs of BASE/blob/SIZE, one after another, by Foundation's
// URLSession (async data(from:), kept alive), each body read whole into a
// Data: the bodies' bytes added up, and of each its first, middle and last
// byte.  main BASE M SIZE
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let args = CommandLine.arguments
if args.count < 4 { print("main BASE M SIZE"); exit(1) }
let m = Int(args[2])!
let url = URL(string: "\(args[1])/blob/\(args[3])")!

func fetchAll() async throws -> (Int, Int) {
  let session = URLSession(configuration: .ephemeral)
  var bytes = 0, sample = 0
  for _ in 0..<m {
    let (b, _) = try await session.data(from: url)
    bytes += b.count
    if !b.isEmpty {
      let s = b.startIndex
      sample += Int(b[s]) + Int(b[s + b.count / 2]) + Int(b[s + b.count - 1])
    }
  }
  return (bytes, sample)
}

do {
  let (bytes, sample) = try await fetchAll()
  print("requests \(m) bytes \(bytes) sample \(sample)")
} catch {
  FileHandle.standardError.write(Data("\(error)\n".utf8))
  exit(1)
}
