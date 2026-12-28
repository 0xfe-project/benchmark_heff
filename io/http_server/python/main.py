import json
import os
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

GREETING = "Hello, World!"


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    wbufsize = -1
    disable_nagle_algorithm = True
    plaintext = json = bytes = 0

    def do_GET(self):
        if self.path == "/plaintext":
            Handler.plaintext += 1
            self.answer(200, "text/plain", GREETING.encode())
        elif self.path.startswith("/json/"):
            Handler.json += 1
            item = {"id": int(self.path[6:]), "message": GREETING}
            self.answer(200, "application/json", json.dumps(item, separators=(",", ":")).encode())
        elif self.path == "/quit":
            print(f"plaintext {Handler.plaintext} json {Handler.json} bytes {Handler.bytes}", flush=True)
            os._exit(0)
        else:
            self.send_error(404)

    def answer(self, status, kind, body):
        Handler.bytes += len(body)
        self.send_response(status)
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *_):
        pass


if len(sys.argv) < 2:
    sys.exit("main PORT")
HTTPServer(("127.0.0.1", int(sys.argv[1])), Handler).serve_forever()
