// http_seq: N GETs of BASE/item/I, one after another, by Foundation's
// URLSession (async data(from:), one session, its HTTP/1.1 connection kept
// alive): the bodies' bytes added up.  main BASE N
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let args = CommandLine.arguments
if args.count < 3 { print("main BASE N"); exit(1) }
let base = args[1], n = Int(args[2])!

func fetchAll() async throws -> Int {
  let session = URLSession(configuration: .ephemeral)
  var bytes = 0
  for i in 0..<n {
    let (body, _) = try await session.data(from: URL(string: "\(base)/item/\(i)")!)
    bytes += body.count
  }
  return bytes
}

do {
  print("requests \(n) bytes \(try await fetchAll())")
} catch {
  FileHandle.standardError.write(Data("\(error)\n".utf8))
  exit(1)
}
