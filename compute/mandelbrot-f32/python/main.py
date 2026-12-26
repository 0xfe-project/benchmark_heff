# mandelbrot-f32: mandelbrot's escape times in single precision over a
# SIZE x SIZE grid of [-1.5, 0.5] x [-1, 1], at most MAXITER iterations;
# prints the sum of the iteration counts.  Python has no float32: each
# operation is done on a double and rounded to float32 (struct 'f'), which
# gives the float32 result exactly for + - * /.
import struct

SIZE = 1600
MAXITER = 200
_F = struct.Struct("f")


def f32(x):
    return _F.unpack(_F.pack(x))[0]


def escape(cr, ci):
    zr = zi = tr = ti = 0.0
    i = 0
    while i < MAXITER and f32(tr + ti) <= 4.0:
        zi = f32(f32(2.0 * zr * zi) + ci)
        zr = f32(f32(tr - ti) + cr)
        tr = f32(zr * zr)
        ti = f32(zi * zi)
        i += 1
    return i


def coord(k, off):
    return f32(f32(2.0 * k / SIZE) - off)


def main():
    acc = 0
    for y in range(SIZE):
        ci = coord(y, 1.0)
        for x in range(SIZE):
            acc += escape(coord(x, 1.5), ci)
    print(acc)


main()
