#!/bin/bash
# SPDX-License-Identifier: MIT
# The check of case request 113: `confpkg build` must run the build commands of the recipe it
# checked, never those of a recipe saved outside an opened folder, even when the path is a link
# that is switched between the two while confpkg runs. Typed input over SSH, as any account:
#   ssh USER@HOST 'OPEN=/path/of/an/opened/folder TRIALS=600 bash -s' < scripts/race-recipe.sh
# Prints "ROW confpkg-recipe-race USER direct=... loop=... trials=N inside=..."; refused/refused/ran
# is the expected result.
set -u
: "${OPEN:?OPEN must name an opened folder}"
TRIALS=${TRIALS:-600}
H=$HOME/race113; rm -rf "$H" "$OPEN/r113"; mkdir -p "$H/out" "$H/work" "$OPEN/r113"
cd "$H"
printf 'name: race-small\nversion: 1\nbuild:\ntrue\n' > rec.recipe
printf 'name: race-small\nversion: 1\nbuild:\ntrue\ntouch %s/MARKER-from-home-recipe\n' "$H" > chg.recipe
cp rec.recipe "$OPEN/r113/"
build() { confpkg build "$1" --sources "$H" --out "$H/out" --work "$OPEN/r113/work" --jobs 1; }
build "$H/chg.recipe" > direct.out 2>&1
direct=ran; grep -q 'refused' direct.out && direct=refused; [ -e MARKER-from-home-recipe ] && direct=RAN
rm -f MARKER-from-home-recipe
( while [ ! -e stop ]; do ln -sfn "$OPEN/r113/rec.recipe" l.a; mv -T l.a r.recipe
    ln -sfn "$H/chg.recipe" l.b; mv -T l.b r.recipe; done ) &
n=0; refused=0; built=0
while [ $n -lt "$TRIALS" ] && [ ! -e MARKER-from-home-recipe ]; do
  build "$H/r.recipe" > last.out 2>&1 && built=$((built+1))
  grep -q refused last.out && refused=$((refused+1))
  n=$((n+1))
done
touch stop; wait
loop=refused; [ -e MARKER-from-home-recipe ] && loop=RAN
# positive control: the recipe inside the opened folder builds
build "$OPEN/r113/rec.recipe" > inside.out 2>&1 && inside=ran || inside=REFUSED
echo "ROW confpkg-recipe-race $(id -un) direct=$direct loop=$loop trials=$n built=$built refused=$refused inside=$inside"
head -1 direct.out
rm -rf "$H" "$OPEN/r113"
