// base64_sha256: input.bin (32 MiB) encoded to Base64 (standard alphabet,
// padded) and decoded back, the round trip compared, and the SHA-256 of
// the bytes and of their Base64 -- Foundation's Data base64 codec and
// CryptoKit's SHA256 (both ship with macOS).
import Foundation
import CryptoKit

func hex(_ d: SHA256.Digest) -> String {
    d.map { String(format: "%02x", $0) }.joined()
}

func main() {
    guard let s = FileManager.default.contents(atPath: "input.bin") else {
        print("no input.bin")
        exit(1)
    }
    let e = s.base64EncodedData()
    let d = Data(base64Encoded: e)
    print("encoded \(e.count)")
    print("roundtrip \(d == s ? "ok" : "differs")")
    print("sha256 \(hex(SHA256.hash(data: s)))")
    print("sha256 of base64 \(hex(SHA256.hash(data: e)))")
}

main()
