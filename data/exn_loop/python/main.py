# exn_loop: validate raises a Failure (an Exception subclass carrying the
# code) when i % 3 == 0; the caller catches it.
N = 200_000_000


class Failure(Exception):
    def __init__(self, code):
        self.code = code


def validate(i):
    if i % 3 == 0:
        raise Failure(i % 7)
    return i % 1000


def main():
    acc = 0
    for i in range(N):
        try:
            v = validate(i)
        except Failure as e:
            v = -e.code
        acc += v
    print(f"sum {acc}")


main()
