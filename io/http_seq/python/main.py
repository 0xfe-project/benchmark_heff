# http_seq: N GETs of BASE/item/I, one after another, by http.client (one
# HTTPConnection, kept alive): the bodies' bytes added up.  main BASE N
import sys
from http.client import HTTPConnection
from urllib.parse import urlsplit


def main():
    if len(sys.argv) < 3:
        print("main BASE N")
        return 1
    base, n = urlsplit(sys.argv[1]), int(sys.argv[2])
    conn = HTTPConnection(base.hostname, base.port)
    nbytes = 0
    for i in range(n):
        conn.request("GET", f"{base.path}/item/{i}")
        nbytes += len(conn.getresponse().read())
    conn.close()
    print(f"requests {n} bytes {nbytes}")
    return 0


sys.exit(main())
