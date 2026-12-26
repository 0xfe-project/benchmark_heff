# smallfiles: N small files made in DIR (file i: "file i\n", i % 50 + 1
# times), the directory listed (sorted), each read back, each removed, and
# DIR removed.  main DIR N
import os
import sys


def main():
    if len(sys.argv) < 3:
        print("main DIR N")
        return 1
    d, n = sys.argv[1], int(sys.argv[2])
    os.makedirs(d, exist_ok=True)
    written = 0
    for i in range(n):
        try:
            with open(os.path.join(d, f"f{i}.txt"), "wb") as f:
                f.write(f"file {i}\n".encode() * (i % 50 + 1))
            written += 1
        except OSError:
            pass
    names = sorted(os.listdir(d))
    nbytes = 0
    for name in names:
        try:
            with open(os.path.join(d, name), "rb") as f:
                nbytes += len(f.read())
        except OSError:
            pass
    removed = 0
    for name in names:
        try:
            os.remove(os.path.join(d, name))
            removed += 1
        except OSError:
            pass
    os.rmdir(d)
    print(f"files {written} listed {len(names)} bytes {nbytes} removed {removed}")
    return 0


sys.exit(main())
