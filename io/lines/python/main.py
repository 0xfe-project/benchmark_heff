# lines: wc and grep at once, a line at a time (iterating a binary file,
# each line with its b'\n'): each line's words (runs of bytes other than
# space and tab: the non-empty pieces of a split at b' ' once tabs are made
# spaces), and whether b"heff" is in it.  main FILE
import sys


def main():
    if len(sys.argv) < 2:
        print("main FILE")
        return 1
    try:
        f = open(sys.argv[1], "rb")
    except OSError:
        print(f"cannot read {sys.argv[1]}")
        return 1
    lines = words = nbytes = matches = 0
    with f:
        for line in f:
            nbytes += len(line)
            if line.endswith(b"\n"):
                lines += 1
                line = line[:-1]
            pieces = line.replace(b"\t", b" ").split(b" ")
            words += len(pieces) - pieces.count(b"")
            if b"heff" in line:
                matches += 1
    print(f"lines {lines} words {words} bytes {nbytes} match {matches}")
    return 0


sys.exit(main())
