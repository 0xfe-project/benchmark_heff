#!/bin/sh
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
DATA="$HERE/../.data"
mkdir -p "$DATA" "$HERE/build"
"$HERE/stop.sh"
(cd "$HERE" && go build -o build/load .)
nohup "$HERE/build/load" >"$DATA/load.log" 2>&1 &
echo $! >"$DATA/load.pid"
