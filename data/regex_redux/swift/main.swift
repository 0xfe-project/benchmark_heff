// regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
// headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
// matches counted, then the five IUB substitutions made one after another;
// prints the counts and the three lengths.  Foundation's
// NSRegularExpression (ICU) on NSStrings.
import Foundation

let variants = [
    "agggtaaa|tttaccct", "[cgt]gggtaaa|tttaccc[acg]", "a[act]ggtaaa|tttacc[agt]t",
    "ag[act]gtaaa|tttac[agt]ct", "agg[act]taaa|ttta[agt]cct", "aggg[acg]aaa|ttt[cgt]ccct",
    "agggt[cgt]aa|tt[acg]accct", "agggta[cgt]a|t[acg]taccct", "agggtaa[cgt]|[acg]ttaccct",
]
let subst = [("tHa[Nt]", "<4>"), ("aND|caN|Ha[DS]|WaS", "<3>"), ("a[NSt]|BY", "<2>"), ("<[^>]*>", "|"), ("\\|[^|][^|]*\\|", "-")]

func replace(_ s: String, _ pattern: String, _ with: String) -> String {
    let re = try! NSRegularExpression(pattern: pattern)
    return re.stringByReplacingMatches(in: s, range: NSRange(location: 0, length: s.utf16.count),
                                       withTemplate: NSRegularExpression.escapedTemplate(for: with))
}

func main() {
    guard let data = FileManager.default.contents(atPath: "input.txt") else {
        print("no input.txt")
        exit(1)
    }
    let text = String(decoding: data, as: UTF8.self)
    let seq = replace(text, ">[^\n]*\n|\n", "")
    var out = ""
    let whole = NSRange(location: 0, length: seq.utf16.count)
    for v in variants {
        out += "\(v) \(try! NSRegularExpression(pattern: v).numberOfMatches(in: seq, range: whole))\n"
    }
    let s = subst.reduce(seq) { replace($0, $1.0, $1.1) }
    print("\(out)\n\(data.count)\n\(seq.utf8.count)\n\(s.utf8.count)")
}

main()
