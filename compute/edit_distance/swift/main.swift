// edit_distance: the Levenshtein distance of two strings of L letters of
// "acgt" (each letter x % 4 of a MINSTD stream, x = x * 48271 % 2147483647,
// from 1 and from 2), by the dynamic programming table kept as two rows.
let L = 15000

func letters(_ seed: Int) -> [UInt8] {
  let acgt = Array("acgt".utf8)
  var x = seed
  var s = [UInt8](repeating: 0, count: L)
  for i in 0..<L {
    x = x * 48271 % 2147483647
    s[i] = acgt[x % 4]
  }
  return s
}

func main() {
  let s = letters(1), t = letters(2)
  var prev = [Int](0...L)
  var cur = [Int](repeating: 0, count: L + 1)
  for i in 1...L {
    cur[0] = i
    let si = s[i - 1]
    for j in 1...L {
      var d = prev[j - 1] + (si != t[j - 1] ? 1 : 0)
      let up = prev[j] + 1, left = cur[j - 1] + 1
      if up < d { d = up }
      if left < d { d = left }
      cur[j] = d
    }
    swap(&prev, &cur)
  }
  print("distance \(prev[L])")
}

main()
