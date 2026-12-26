# pipe: stdin to stdout, a line at a time (iterating sys.stdin.buffer, the
# buffered sys.stdout.buffer written): each line as b"N\tLINE\n", N its
# number from 1, LINE with a-z made A-Z (bytes.upper: ASCII only).
import sys


def main():
    write = sys.stdout.buffer.write
    for no, line in enumerate(sys.stdin.buffer, 1):
        if line.endswith(b"\n"):
            line = line[:-1]
        write(b"%d\t%s\n" % (no, line.upper()))
    sys.stdout.buffer.flush()


main()
