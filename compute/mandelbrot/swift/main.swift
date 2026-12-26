// mandelbrot: the escape time of each point of a SIZE x SIZE grid over
// [-1.5, 0.5] x [-1, 1], at most MAXITER iterations of z = z^2 + c while
// |z|^2 <= 4, on Double; prints the sum of the iteration counts.  (swiftc
// does not fuse a*b+c into a fused multiply-add.)
let SIZE = 1600
let MAXITER = 200

func escape(_ cr: Double, _ ci: Double) -> Int {
  var zr = 0.0, zi = 0.0, tr = 0.0, ti = 0.0
  var i = 0
  while i < MAXITER && tr + ti <= 4.0 {
    zi = 2.0 * zr * zi + ci
    zr = tr - ti + cr
    tr = zr * zr
    ti = zi * zi
    i += 1
  }
  return i
}

func main() {
  var acc = 0
  for y in 0..<SIZE {
    let ci = 2.0 * Double(y) / Double(SIZE) - 1.0
    for x in 0..<SIZE {
      let cr = 2.0 * Double(x) / Double(SIZE) - 1.5
      acc += escape(cr, ci)
    }
  }
  print(acc)
}

main()
