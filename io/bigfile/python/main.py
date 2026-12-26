# bigfile: read IN whole, sum its bytes and count newlines, write it to
# OUT, read OUT back and compare, remove OUT.  main IN OUT
import os
import sys


def main():
    if len(sys.argv) < 3:
        print("main IN OUT")
        return 1
    src, dst = sys.argv[1], sys.argv[2]
    try:
        with open(src, "rb") as f:
            s = f.read()
    except OSError:
        print(f"cannot read {src}")
        return 1
    total, nl = sum(s), s.count(b"\n")
    try:
        with open(dst, "wb") as f:
            f.write(s)
    except OSError:
        print(f"cannot write {dst}")
        return 1
    try:
        with open(dst, "rb") as f:
            back = f.read()
    except OSError:
        back = None
    os.remove(dst)
    copy = "unread" if back is None else "ok" if back == s else "differs"
    print(f"bytes {len(s)} lines {nl} sum {total} copy {copy}")
    return 0


sys.exit(main())
