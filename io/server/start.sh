#!/bin/sh
# Start the io group's HTTP server (built if needed) in the background, once:
# a server already answering is kept.  Its pid in ../.data/server.pid.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
DATA="$HERE/../.data"
ADDR=127.0.0.1:18089
mkdir -p "$DATA" "$HERE/build"
if curl -sf "http://$ADDR/ping" >/dev/null 2>&1; then exit 0; fi
(cd "$HERE" && go build -o build/server .)
nohup "$HERE/build/server" -addr "$ADDR" >"$DATA/server.log" 2>&1 &
echo $! >"$DATA/server.pid"
i=0
until curl -sf "http://$ADDR/ping" >/dev/null 2>&1; do
  i=$((i + 1))
  if [ $i -gt 100 ]; then echo "server did not start" >&2; exit 1; fi
  sleep 0.05
done
