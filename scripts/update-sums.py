#!/usr/bin/env python3
# Fill the checksums of the recipes: "@SHA@" after a source file becomes the sha256 of that file
# in the sources folder; the checksum after a folder of our own (files/..., tools) is recomputed
# every time, because its content is written here. A recorded checksum of a source file is never
# changed: a mismatch is reported. Usage: update-sums.py SOURCES-FOLDER [RECIPE...]
import glob, hashlib, os, subprocess, sys
here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = sys.argv[1]
recipes = sys.argv[2:] or sorted(glob.glob(os.path.join(here, "recipes", "*.recipe")))
bad = 0
for r in recipes:
    lines = open(r).read().split("\n")
    changed = False
    for i, line in enumerate(lines):
        if line == "build:":
            break
        if not line.startswith("source:"):
            continue
        name, want = line[7:].split()
        local = os.path.join(here, name)
        if os.path.isdir(local):
            got = subprocess.run([os.path.join(here, "tools", "confpkg"), "treesum", local],
                                 capture_output=True, text=True, check=True).stdout.split()[0]
        else:
            got = hashlib.sha256(open(os.path.join(src, name), "rb").read()).hexdigest()
            if want not in ("@SHA@", got):
                print(f"MISMATCH {r}: {name} recorded {want} file {got}")
                bad += 1
                continue
        if want != got:
            lines[i] = f"source: {name} {got}"
            changed = True
    if changed:
        open(r, "w").write("\n".join(lines))
        print("updated", os.path.basename(r))
sys.exit(1 if bad else 0)
