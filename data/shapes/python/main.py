# shapes: a list of shape objects (a class per kind, each with area,
# perimeter and scale methods), measured and rescaled in place.
import math

COUNT = 1000
PASSES = 100_000
PI = 3.141592653589793


class Circle:
    __slots__ = ("a",)

    def __init__(self, a):
        self.a = a

    def area(self):
        return PI * self.a * self.a

    def perimeter(self):
        return 2.0 * PI * self.a

    def scale(self, f):
        self.a *= f


class Rect:
    __slots__ = ("a", "b")

    def __init__(self, a, b):
        self.a, self.b = a, b

    def area(self):
        return self.a * self.b

    def perimeter(self):
        return 2.0 * (self.a + self.b)

    def scale(self, f):
        self.a *= f
        self.b *= f


class Tri:
    __slots__ = ("a", "b", "c")

    def __init__(self, a, b, c):
        self.a, self.b, self.c = a, b, c

    def area(self):
        h = (self.a + self.b + self.c) * 0.5
        return math.sqrt(h * (h - self.a) * (h - self.b) * (h - self.c))

    def perimeter(self):
        return self.a + self.b + self.c

    def scale(self, f):
        self.a *= f
        self.b *= f
        self.c *= f


def shape(k):
    if k % 3 == 0:
        return Circle(1.0 + (k % 17) * 0.25)
    if k % 3 == 1:
        return Rect(1.0 + (k % 13) * 0.5, 2.0 + (k % 7) * 0.25)
    t = (k % 5) * 0.5
    return Tri(3.0 + t, 4.0 + t, 5.0 + t)


def main():
    ss = [shape(k) for k in range(COUNT)]
    acc = 0.0
    for p in range(PASSES):
        for s in ss:
            acc = acc + s.area()
            acc = acc + s.perimeter()
        f = 1.25 if p % 2 == 0 else 0.8
        for s in ss:
            s.scale(f)
    print(f"check {math.floor(acc)}")


main()
