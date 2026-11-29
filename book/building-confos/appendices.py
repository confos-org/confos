#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Write appendices B (dependencies) and C (licences) of "Building ConfOS" from recipes/ and sources.tsv.
# Usage: gen-appendices.py TREE OUT.md
import csv, sys
from collections import OrderedDict
from pathlib import Path

tree, out = Path(sys.argv[1]), Path(sys.argv[2])
release = next(l.split('"')[1] for l in (tree / "files/confos/confos").read_text().splitlines() if l.startswith("VERSION = "))
order = [l.strip() for l in (tree / "recipes/ORDER").read_text().splitlines() if l.strip() and not l.startswith("#")]
rec = OrderedDict()
for name in order:
    head = {"needs": [], "source": []}
    for line in (tree / f"recipes/{name}.recipe").read_text().splitlines():
        if line == "build:":
            break
        k, _, v = line.partition(": ")
        if k in ("needs", "source"):
            head[k] += [v] if k == "source" else v.split()
        elif k in ("name", "version"):
            head[k] = v
    rec[name] = head
by_file = {}
with open(tree / "sources.tsv", newline="") as f:
    for row in csv.DictReader(f, delimiter="\t"):
        by_file[Path(row["url"]).name] = row["licence"]

needed_by = {n: [] for n in rec}
for n, h in rec.items():
    for d in h["needs"]:
        needed_by[d].append(n)

o = []
o.append("# Appendix B. Dependencies\n")
o.append("Every recipe needs the build set while it is built, and the build set is not repeated in its `needs:` line:")
o.append("glibc, linux-headers, binutils, gcc, make, bash, coreutils, sed, grep, gawk, diffutils, findutils, tar, gzip,")
o.append("xz, bzip2, patch, file and pkgconf (`FORMAT.md`). The list below gives, for every package in the order of")
o.append("chapter 8, what its recipe needs beyond the build set, and which recipes need it in their turn. These are")
o.append("needs at build time only; ConfOS has no dependencies at run time between `package` lines (section 9.3). The")
o.append("list is made from the `needs:` lines of `recipes/`.\n")
for n, h in rec.items():
    o.append(f"{n}-{h['version']}")
    needs = ", ".join(h["needs"]) if h["needs"] else "only the build set"
    by = ", ".join(needed_by[n]) if needed_by[n] else "no recipe names it"
    o.append(f":   Needs: {needs}. Needed by: {by}.\n")

groups = OrderedDict()
for n, h in rec.items():
    files = [s.split()[0] for s in h["source"]]
    tarball = next((f for f in files if f in by_file and not f.endswith(".patch")), None)
    lic = by_file[tarball] if tarball else "MIT (ConfOS)"
    groups.setdefault(lic, []).append(f"{n}-{h['version']}")
o.append("# Appendix C. Licences\n")
o.append("## The code of ConfOS\n")
o.append("The code of ConfOS (the recipes, the tools `confpkg`, `confos` and `confos-assemble`, the files of the packages")
o.append("base-files, confos and confos-boot, the guards and the scripts of the build) is under the MIT licence")
o.append("(`SPDX-License-Identifier: MIT`). The licence of the text of this book is named at publication.\n")
o.append("## The programs\n")
o.append("Every other program keeps the licence its authors gave it; the licence files are in its source archive,")
o.append("untouched, and ConfOS does not change them. The guards of ConfOS change the source of some programs at build")
o.append("time (section 9.12); the changed programs remain under their own licences. The patches of section 3.3 are")
o.append("under the licence of the program they patch. The licences below are written as")
o.append("`sources.tsv` records them, and grouped by licence; each package is named once, by its main source.\n")
for lic in sorted(groups, key=lambda l: (-len(groups[l]), l.lower())):
    o.append(f"{lic}")
    o.append(f":   {', '.join(groups[lic])}.\n")
o.append(f"The sources that only the update states of {release} use (`tzdata2026f.tar.gz`, `iana-etc-20261119.tar.gz`) have")
o.append("the licences of the versions above.")
out.write_text("\n".join(o) + "\n")
print(f"packages {len(rec)}, licence groups {len(groups)}")
