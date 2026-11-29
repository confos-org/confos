#!/bin/bash
# Run inside a booted ConfOS: rebuild every package of recipes/ORDER from the same sources and
# recipes with the system's own tools, and compare each new package with the original one.
# Usage: rebuild-inside.sh TREE SOURCES ORIGINAL-PACKAGES OUT [JOBS]
#   TREE: this build tree (recipes/, tools/, files/); OUT receives packages/, logs and REBUILD.tsv
set -uo pipefail
T=$1; S=$2; ORIG=$3; OUT=$4; JOBS=${5:-$(nproc)}
mkdir -p "$OUT/packages" "$OUT/work"
tsv=$OUT/REBUILD.tsv
[ -f "$tsv" ] || printf 'package\trebuilt\tidentical\tcause\n' > "$tsv"
payload() {  # the passport without the built-with line, followed by nothing else
  confpkg info "$1" | grep -v '^built-with '
}
for name in $(grep -v '^#' "$T/recipes/ORDER"); do
  grep -q "^$name	" "$tsv" && continue
  ver=$(sed -n 's/^version: //p' "$T/recipes/$name.recipe")
  echo "== $name-$ver start $(date -u +%T)"
  if confpkg build "$T/recipes/$name.recipe" --sources "$S:$T" --out "$OUT/packages" \
       --work "$OUT/work" --jobs "$JOBS" > "$OUT/packages/$name.stdout" 2>&1; then
    new=$OUT/packages/$name-$ver.confpkg; old=$ORIG/$name-$ver.confpkg
    if cmp -s "$new" "$old"; then
      printf '%s\tyes\tyes\t\n' "$name" >> "$tsv"
    elif cmp -s <(payload "$new") <(payload "$old"); then
      printf '%s\tyes\tno\tsame files; archives differ only in the built-with line of the passport\n' "$name" >> "$tsv"
    else
      n=$(diff <(payload "$new") <(payload "$old") | grep -c '^<')
      printf '%s\tyes\tno\t%s passport lines differ (see diffs/%s.diff)\n' "$name" "$n" "$name" >> "$tsv"
      mkdir -p "$OUT/diffs"; diff <(payload "$old") <(payload "$new") > "$OUT/diffs/$name.diff"
    fi
  else
    printf '%s\tno\t-\tbuild failed, see packages/%s-%s.log\n' "$name" "$name" "$ver" >> "$tsv"
  fi
  echo "== $name-$ver done $(date -u +%T)"
done
echo "== rebuild complete $(date -u +%T)"
