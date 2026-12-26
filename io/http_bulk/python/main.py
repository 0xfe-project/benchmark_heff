# http_bulk: M GETs of BASE/blob/SIZE, one after another, by http.client
# (one HTTPConnection, kept alive), each body read whole: the bodies' bytes
# added up, and of each its first, middle and last byte.  main BASE M SIZE
import sys
from http.client import HTTPConnection
from urllib.parse import urlsplit


def main():
    if len(sys.argv) < 4:
        print("main BASE M SIZE")
        return 1
    base, m, size = urlsplit(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
    conn = HTTPConnection(base.hostname, base.port)
    nbytes = sample = 0
    for _ in range(m):
        conn.request("GET", f"{base.path}/blob/{size}")
        b = conn.getresponse().read()
        nbytes += len(b)
        if b:
            sample += b[0] + b[len(b) // 2] + b[-1]
    conn.close()
    print(f"requests {m} bytes {nbytes} sample {sample}")
    return 0


sys.exit(main())
