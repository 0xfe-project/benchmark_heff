// bigrams: the text read as a String, split(separator: "\n") into lines and
// each line split(separator: " ") into words (Substrings); each word counted
// in a Dictionary<String, Int>, and each pair of consecutive words on a line
// (a key String(a) + " " + String(b)) in another; the bigram keys sorted().
import Foundation

let P = 1000000007

// the most frequent key, the smallest of those tied
func top(_ counts: [String: Int]) -> (String, Int) {
    var best = ("", 0)
    for (k, n) in counts where n > best.1 || (n == best.1 && k < best.0) {
        best = (k, n)
    }
    return best
}

func main() {
    guard let text = try? String(contentsOfFile: "input.txt", encoding: .utf8) else {
        print("no input.txt")
        exit(1)
    }
    var counts1: [String: Int] = [:]
    var counts2: [String: Int] = [:]
    var words = 0, bigrams = 0
    for line in text.split(separator: "\n") {
        let ws = line.split(separator: " ")
        for (i, w) in ws.enumerated() {
            counts1[String(w), default: 0] += 1
            words += 1
            if i > 0 {
                counts2[String(ws[i - 1]) + " " + String(w), default: 0] += 1
                bigrams += 1
            }
        }
    }
    let keys = counts2.keys.sorted()
    var check = 0
    for (r, k) in keys.enumerated() {
        check = (check + (r + 1) * counts2[k]!) % P
    }
    let (tw, tn) = top(counts1)
    let (tb, tbn) = top(counts2)
    print("words \(words)\nbigrams \(bigrams)\ndistinct_words \(counts1.count)\ndistinct_bigrams \(counts2.count)")
    print("top_word \(tw) \(tn)\ntop_bigram \(tb) \(tbn)\ncheck \(check)")
}

main()
