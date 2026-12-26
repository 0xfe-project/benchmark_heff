#!/bin/sh
# Build the vendored network package (hackage's network-3.2.9.0, built
# against GHC's boot packages: no package index) once, by its Setup.hs,
# into a package db of its own here; print that db, for `ghc -package-db`.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
V=$(ghc --numeric-version)
DB="$HERE/build/db-$V"
if ! ghc-pkg --package-db="$DB" list 2>/dev/null | grep -q 'network-'; then
  rm -rf "$HERE/build/$V" "$DB"
  mkdir -p "$HERE/build/$V"
  ghc-pkg init "$DB"
  SRC="$HERE/network-3.2.9.0"
  W="$HERE/build/$V/work"
  cp -R "$SRC" "$W"
  (cd "$W" &&
    ghc -v0 -o setup Setup.hs -outputdir setup-obj &&
    ./setup configure -v0 --package-db=clear --package-db=global --package-db="$DB" \
      --prefix="$HERE/build/$V/inst" --disable-library-profiling --disable-shared --ghc-option=-O2 &&
    ./setup build -v0 && ./setup install -v0) >&2
fi
echo "$DB"
