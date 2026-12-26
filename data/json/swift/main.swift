// json: input.json parsed into a tree by Foundation's JSONSerialization
// (NSDictionary, NSArray, NSNumber, NSString, NSNull), the tree
// walked (how many objects, arrays, numbers and their sum, strings and
// their bytes, booleans and nulls), then written back as minified JSON by
// JSONSerialization (slashes not escaped), whose length is printed.
import Foundation

#if canImport(Darwin)
func isBoolean(_ n: NSNumber) -> Bool { CFGetTypeID(n) == CFBooleanGetTypeID() }
#else
func isBoolean(_ n: NSNumber) -> Bool { n.objCType.pointee == 0x63 }
#endif

struct Tally { var objects = 0, arrays = 0, numbers = 0, sum = 0, strings = 0, bytes = 0, bools = 0, nulls = 0 }

// Switched on as AnyObject with class casts (NSDictionary, NSArray, ...):
// casting Any to the bridged Swift types ([String: Any], String) instead
// bridges every container and makes the walk about 6x slower.
func walk(_ v: AnyObject, _ t: inout Tally) {
    switch v {
    case let d as NSDictionary: t.objects += 1; for x in d.objectEnumerator() { walk(x as AnyObject, &t) }
    case let a as NSArray: t.arrays += 1; for x in a { walk(x as AnyObject, &t) }
    case let s as NSString: t.strings += 1; t.bytes += s.lengthOfBytes(using: String.Encoding.utf8.rawValue)
    case let n as NSNumber:
        if isBoolean(n) { t.bools += 1 } else { t.numbers += 1; t.sum += Int(n.int64Value) }
    case is NSNull: t.nulls += 1
    default: fatalError("unexpected \(type(of: v))")
    }
}

func main() throws {
    guard let text = FileManager.default.contents(atPath: "input.json") else {
        print("no input.json")
        exit(1)
    }
    let root = try JSONSerialization.jsonObject(with: text, options: [.fragmentsAllowed])
    var t = Tally()
    walk(root as AnyObject, &t)
    let out = try JSONSerialization.data(withJSONObject: root, options: [.fragmentsAllowed, .withoutEscapingSlashes])
    print("objects \(t.objects) arrays \(t.arrays) numbers \(t.numbers) sum \(t.sum) strings \(t.strings) bytes \(t.bytes) bools \(t.bools) nulls \(t.nulls)\nlength \(out.count)")
}

try main()
