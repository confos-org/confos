#!/bin/bash
# SPDX-License-Identifier: MIT
# Checks of `confos apply` (every check is about the object then used): what apply checks (a recipe beside the declaration, a
# source beside it, a release folder brought by `base RELEASE FOLDER SHA256`) must be what it
# builds, even when a session switches the file or folder between a recorded and an unrecorded
# one while apply runs. Run as root over SSH (typed input), on a throw-away installation:
#   ssh root@HOST 'MODE=recipe|source|tree TRIALS=N bash -s' < scripts/race-apply.sh
# The unrecorded variant writes a marker when its build commands run; it always fails the check
# apply makes (recipe: it names another version; source and tree: another checksum), so it runs
# only if apply builds something other than what it checked. Each declaration also has a
# `file` line with a wrong checksum, so every apply stops after the packages are built (no restart).
# Prints "ROW apply-race-MODE root marker=absent|PRESENT trials=N" (absent is the expected result).
set -u
MODE=${MODE:?MODE is recipe, source or tree}
TRIALS=${TRIALS:-100}
D=/data/confos/race-$MODE; M=/data/confos/MARKER-$MODE
rm -rf "$D" "$M"; mkdir -p "$D"; cd "$D"
cp -r /etc/confos/declaration/. .
main=$(ls *.conf | grep -v keys.conf | head -1)
grep -v '^base ' "$main" > decl.conf
base=$(grep '^base ' "$main" | awk '{print $2}')
echo x > x.txt
echo "file /usr/local/share/race-x 0644 $(printf '0%.0s' $(seq 64)) x.txt" >> decl.conf
case $MODE in
  recipe)
    echo "base $base" >> decl.conf
    printf 'name: race-hello\nversion: 1\nbuild:\nmkdir -p $DEST/usr/share/race-hello\necho A > $DEST/usr/share/race-hello/v\n' > A.recipe
    { sed 's/^version: 1$/version: 2/' A.recipe; echo "touch $M"; } > B.recipe   # fails the check: another version
    echo "package race-hello 1 hello.recipe SUM" >> decl.conf   # SUM: the sum of A.recipe, set each trial
    a=A.recipe b=B.recipe target=hello.recipe ;;
  source)
    echo "base $base" >> decl.conf
    printf 'mkdir -p "$DEST/usr/share/race-src"; echo A > "$DEST/usr/share/race-src/v"\n' > A.sh
    { cat A.sh; echo "touch $M"; } > B.sh
    printf 'name: race-src\nversion: 1\nsource: s.sh %s\nbuild:\nbash $SOURCES/s.sh\n' "$(sha256sum A.sh | cut -d' ' -f1)" > src.recipe
    echo "package race-src 1 src.recipe SUM" >> decl.conf
    a=A.sh b=B.sh target=s.sh ;;
  tree)
    cp -r /system/tree A
    rm -rf A/__pycache__; cp -r A B
    sed -i "s|^install -d -m 0700 root\$|install -d -m 0700 root\ntouch $M|" B/recipes/base-files.recipe
    grep -q "touch $M" B/recipes/base-files.recipe || { echo "cannot make the variant"; exit 1; }
    echo "base $base T $(confpkg treesum A | cut -d' ' -f1)" >> decl.conf
    a=A b=B target=T ;;
esac
ln -sfn "$a" "$target"
( while [ ! -e stop ]; do ln -sfn "$a" l.a; mv -T l.a "$target"; ln -sfn "$b" l.b; mv -T l.b "$target"; done ) &
n=0
while [ $n -lt "$TRIALS" ] && [ ! -e "$M" ]; do
  # a new recipe checksum each trial, so that every apply builds again (no package in the store fits)
  case $MODE in
    recipe) for f in A.recipe B.recipe; do { echo "# trial $n"; grep -v "^# trial" $f; } > $f.n; mv $f.n $f; done ;;
    source) { echo "# trial $n"; grep -v "^# trial" src.recipe; } > src.n; mv src.n src.recipe ;;
  esac
  # since 0.81 the line pins the recipe beside the declaration by its SHA-256
  case $MODE in
    recipe) sed -i "s/^\(package race-hello 1 hello.recipe\) .*/\1 $(sha256sum A.recipe | cut -d' ' -f1)/" decl.conf ;;
    source) sed -i "s/^\(package race-src 1 src.recipe\) .*/\1 $(sha256sum src.recipe | cut -d' ' -f1)/" decl.conf ;;
  esac
  confos apply "$D/decl.conf" > last.out 2>&1
  n=$((n+1))
done
touch stop; wait
marker=absent; [ -e "$M" ] && marker=PRESENT
echo "ROW apply-race-$MODE $(id -un) marker=$marker trials=$n"
tail -1 last.out
cd /; rm -rf "$D" "$M"
