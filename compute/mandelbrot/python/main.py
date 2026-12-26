# mandelbrot: the escape time of each point of a SIZE x SIZE grid over
# [-1.5, 0.5] x [-1, 1], at most MAXITER iterations of z = z^2 + c while
# |z|^2 <= 4, on float (double); prints the sum of the iteration counts.
SIZE = 1600
MAXITER = 200


def escape(cr, ci):
    zr = zi = tr = ti = 0.0
    i = 0
    while i < MAXITER and tr + ti <= 4.0:
        zi = 2.0 * zr * zi + ci
        zr = tr - ti + cr
        tr = zr * zr
        ti = zi * zi
        i += 1
    return i


def main():
    acc = 0
    for y in range(SIZE):
        ci = 2.0 * y / SIZE - 1.0
        for x in range(SIZE):
            acc += escape(2.0 * x / SIZE - 1.5, ci)
    print(acc)


main()
