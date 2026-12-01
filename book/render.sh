#!/bin/bash
# SPDX-License-Identifier: MIT
# Render one text of the ConfOS books from its one source into its four forms.
# Usage: book/render.sh TEXT VERSION OUTDIR
#   TEXT     a folder under book/ (for example what-is-confos), or the path of any folder that holds a
#            text.md (Markdown with a header: title, date, lang)
#   VERSION  the release the text describes; it is printed on the first page and names the files
#   OUTDIR   the folder that receives the forms (created if missing):
#              NAME-VERSION/               pages to read on a site, one per chapter; index.html is the first page
#              NAME-VERSION-NOCHUNKS.html  the whole text as one HTML file (the logo and the style inside it)
#              NAME-VERSION.tar.xz         an archive of the pages
#              NAME-VERSION.pdf            the PDF
# Optional: TEXT/render.yaml, a pandoc defaults file of the text (for example split-level: 2 for one page per
# section, top-level-division: chapter). Environment: FORMS (default "pages single archive pdf");
# LABELS_FILE optionally supplies an external labels file (default: book/labels-LANG.yaml).
# Needs pandoc 3.1 or later, xelatex with fontspec, polyglossia and fvextra, the DejaVu fonts, tar and xz.
# In the PDF every table stays whole on one page (filters/table-whole.lua); a table taller than a page
# stops the rendering. The archive and the PDF carry the date of the text as their time, so the same source gives the same bytes.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
die() { echo "render.sh: $*" >&2; exit 1; }
[ $# -eq 3 ] || die "usage: render.sh TEXT VERSION OUTDIR"
text=$1 version=$2 out=$3
if [ -d "$here/$text" ]; then dir=$here/$text; else dir=$(realpath "$text"); fi
src=$dir/text.md
[ -f "$src" ] || die "no text.md in $dir"
name=$(basename "$dir") base=$(basename "$dir")-$version
field() { awk -v k="$1" 'NR==1&&$0!="---"{exit} NR>1&&$0=="---"{exit} NR>1&&index($0,k": ")==1{print substr($0,length(k)+3); exit}' "$src"; }
lang=$(field lang); lang=${lang:-en}
labels=${LABELS_FILE:-"$here/labels-$lang.yaml"}
[ -f "$labels" ] || die "no labels file $labels for the language $lang"
when=$(field source-date); when=${when:-$(field date)}   # source-date: YYYY-MM-DD when the date is not in English
[ -n "$when" ] || die "the header of $src has no date"
export SOURCE_DATE_EPOCH=$(date -u -d "$when" +%s) FORCE_SOURCE_DATE=1 TZ=UTC
forms=${FORMS:-pages single archive pdf}
mkdir -p "$out"; out=$(realpath "$out")
case $lang in en) babel=english ;; ru) babel=russian ;; *) die "no language name for $lang" ;; esac
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
# The opening (the text between the header and the first chapter) stands on the first page, under the
# title and above the contents, in every form; the rest is the body.
awk -v h="$tmp/head.md" -v o="$tmp/opening.md" -v b="$tmp/body.md" '
  NR==1 && $0=="---" {state="head"; print > h; next}
  state=="head" {print > h; if ($0=="---") state="opening"; next}
  state=="opening" && /^# / {state="body"}
  state=="opening" {print > o; next}
  {print > b}' "$src"
touch "$tmp/opening.md"; cat "$tmp/head.md" "$tmp/body.md" > "$tmp/text.md"
opening() { pandoc --from markdown -t "$1" "$tmp/opening.md"; }
opts=(--from markdown --metadata-file "$labels" -M version="$version" --toc --toc-depth=2)
# The HTML forms keep the tabs of the examples as tabs (a program such as wpa_passphrase prints them); the PDF shows
# them as spaces, which the text says where it matters.
html=(--preserve-tabs)
[ -f "$dir/render.yaml" ] && opts+=(--defaults "$dir/render.yaml")

if [[ " $forms " == *" pages "* || " $forms " == *" archive "* ]]; then
  pandoc "${opts[@]}" "${html[@]}" "$tmp/text.md" -t chunkedhtml -V opening="$(opening html)" --template "$here/templates/pages.html" \
    -M logo=confos-logo.svg -o "$tmp/pages"
  mv "$tmp/pages" "$tmp/$base"   # (pandoc writes a zip file when the name has an extension, as 0.81 has)
  rm -f "$tmp/$base/sitemap.json"
  cp "$here/style.css" "$here/logo/confos-logo.svg" "$tmp/$base/"
  chmod -R u=rwX,go=rX "$tmp/$base"
fi
if [[ " $forms " == *" archive "* ]]; then
  tar -C "$tmp" --sort=name --mtime="@$SOURCE_DATE_EPOCH" --owner=0 --group=0 --numeric-owner \
    --format=gnu -cf - "$base" | xz -9 -T1 > "$out/$base.tar.xz"
fi
if [[ " $forms " == *" pages "* ]]; then
  rm -rf "$out/$base"; mv "$tmp/$base" "$out/$base"
fi
if [[ " $forms " == *" single "* ]]; then
  pandoc "${opts[@]}" "${html[@]}" "$tmp/text.md" -s -t html -V opening="$(opening html)" --template "$here/templates/single.html" \
    --css "$here/style.css" -M logo="$here/logo/confos-logo.svg" --embed-resources \
    -o "$out/$base-NOCHUNKS.html"
fi
if [[ " $forms " == *" pdf "* ]]; then
  pandoc "${opts[@]}" "$tmp/text.md" -t latex -V opening="$(opening latex)" -V babel-name=$babel --template "$here/templates/book.latex" \
    -M logo="$here/logo/confos-logo.pdf" --lua-filter "$here/filters/long-hex.lua" --lua-filter "$here/filters/table-whole.lua" --pdf-engine=xelatex -o "$out/$base.pdf"
  # The PDF engine derives the document identifier from the name of its temporary folder; replace it, at the
  # same length, by a checksum of the rest of the file, so that the same source gives the same bytes.
  python3 -I -c '
import hashlib, re, sys
p = sys.argv[1]; d = open(p, "rb").read()
pat = re.compile(rb"/ID\s*\[\s*<([0-9a-fA-F]+)>\s*<([0-9a-fA-F]+)>\s*\]")
blank = pat.sub(lambda m: m.group(0).replace(m.group(1), b"0" * len(m.group(1))).replace(m.group(2), b"0" * len(m.group(2))), d)
h = hashlib.sha256(blank).hexdigest().encode()
d = pat.sub(lambda m: m.group(0).replace(m.group(1), h[:len(m.group(1))]).replace(m.group(2), h[:len(m.group(2))]), d)
open(p, "wb").write(d)' "$out/$base.pdf"
fi
for f in "$out/$base" "$out/$base-NOCHUNKS.html" "$out/$base.tar.xz" "$out/$base.pdf"; do
  [ -e "$f" ] && echo "MADE $f"
done
exit 0
