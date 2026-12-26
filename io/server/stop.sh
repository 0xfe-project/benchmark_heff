#!/bin/sh
# Stop the server start.sh started, if it is running.
HERE=$(cd "$(dirname "$0")" && pwd)
PID="$HERE/../.data/server.pid"
if [ -f "$PID" ]; then kill "$(cat "$PID")" 2>/dev/null; rm -f "$PID"; fi
exit 0
