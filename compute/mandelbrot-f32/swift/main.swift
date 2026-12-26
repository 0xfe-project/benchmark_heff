// mandelbrot-f32: mandelbrot's escape times on Float (single precision)
// over a SIZE x SIZE grid of [-1.5, 0.5] x [-1, 1], at most MAXITER
// iterations; prints the sum of the iteration counts.  (swiftc does not
// fuse a*b+c into a fused multiply-add.)
let SIZE = 1600
let MAXITER = 200

func escape(_ cr: Float, _ ci: Float) -> Int {
  var zr: Float = 0, zi: Float = 0, tr: Float = 0, ti: Float = 0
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

func coord(_ k: Int, _ off: Float) -> Float { 2.0 * Float(k) / Float(SIZE) - off }

func main() {
  var acc = 0
  for y in 0..<SIZE {
    let ci = coord(y, 1.0)
    for x in 0..<SIZE { acc += escape(coord(x, 1.5), ci) }
  }
  print(acc)
}

main()
