#!/bin/bash
# Fetch every source listed in sources.urls into $SRC (skips files already present).
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
# local.env: optional settings of one machine, not part of the tree
[ -f "$here/local.env" ] && . "$here/local.env"
: "${SRC:?set SRC to the folder of the sources}"
mkdir -p "$SRC"
cd "$SRC"
while read -r url; do
  [ -z "$url" ] && continue
  f=${url##*/}
  [ -s "$f" ] && continue
  curl -fL --retry 3 -o "$f.part" "$url" && mv "$f.part" "$f" || echo "FAILED $url" >&2
done < "$here/sources.urls"
