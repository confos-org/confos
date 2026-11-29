#!/bin/bash
# Stage 3 of the bootstrap, run as root inside the chroot: build every recipe of recipes/ORDER
# into a confpkg package in /packages and install it into this root, in order.
# A package already in /packages that was built from the same recipe is not built again.
# Usage: stage3-packages.sh [FIRST-PACKAGE]   (start at FIRST-PACKAGE)
set -euo pipefail
umask 022
T=/confos
CONFPKG="python3 $T/tools/confpkg"
started=${1:+no}
mkdir -p /var/tmp/confpkg-work
python3 $T/scripts/check-order.py $T
for name in $(grep -v '^#' $T/recipes/ORDER); do
  [ "$started" = no ] && { [ "$name" = "$1" ] && started=yes || continue; }
  r=$T/recipes/$name.recipe
  ver=$(sed -n 's/^version: //p' $r)
  pkg=/packages/$name-$ver.confpkg
  want=$(sha256sum $r | cut -d' ' -f1)
  if [ -f $pkg ] && $CONFPKG info $pkg | grep -c "^recipe $name.recipe sha256 $want$" > /dev/null; then
    echo "== $name-$ver: package present"
  else
    echo "== $name-$ver: build start $(date -u +%T)"
    $CONFPKG build $r --sources /sources:$T --out /packages --work /var/tmp/confpkg-work --jobs ${JOBS:-4}
    echo "== $name-$ver: built $(date -u +%T)"
  fi
  inst=/usr/lib/confpkg/$name.passport
  if [ -f $inst ] && cmp -s $inst <($CONFPKG info $pkg); then
    echo "== $name-$ver: installed"
  else
    $CONFPKG install --root / $pkg
  fi
done
echo "== stage 3 complete $(date -u +%T)"
