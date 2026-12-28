#!/bin/sh
HERE=$(cd "$(dirname "$0")" && pwd)
PID="$HERE/../.data/load.pid"
if [ -f "$PID" ]; then kill "$(cat "$PID")" 2>/dev/null; rm -f "$PID"; fi
exit 0
