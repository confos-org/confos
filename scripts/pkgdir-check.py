# SPDX-License-Identifier: MIT
# Check every .confpkg of PKGDIR against the recipes of a git tag and the package set of its base.conf.
import subprocess, sys, os, hashlib, tarfile, lzma
pkgdir, repo, tag = sys.argv[1:4]
def git(*a): return subprocess.run(["git", "-C", repo, *a], capture_output=True, check=True).stdout
base = git("show", f"{tag}:declarations/base.conf").decode()
named = {f"{l.split()[1]}-{l.split()[2]}" for l in base.splitlines() if l.startswith("package ")}
recipes = {}
for path in git("ls-tree", "--name-only", f"{tag}", "recipes/").decode().split():
    recipes[os.path.basename(path)] = hashlib.sha256(git("show", f"{tag}:{path}")).hexdigest()
ok = bad = 0; extra = []
for f in sorted(os.listdir(pkgdir)):
    if not f.endswith(".confpkg"): continue
    with tarfile.open(os.path.join(pkgdir, f), "r:xz") as t:
        m = t.next(); pp = t.extractfile(m).read().decode()
    kv = {l.split()[0]: l.split()[1:] for l in pp.splitlines() if l.split() and l.split()[0] in ("name", "version", "recipe")}
    nv = f"{kv['name'][0]}-{kv['version'][0]}"
    rname, rsha = kv["recipe"][0], kv["recipe"][2]
    match = recipes.get(rname) == rsha
    innamed = nv in named
    state = "tag-recipe" if match else "OTHER-recipe"
    print(f"{f}\t{nv}\t{rname}\t{rsha[:16]}\t{state}\t{'in-0.70-set' if innamed else 'NOT-in-0.70-set'}")
    if innamed and match: ok += 1
    else: bad += 1
missing = sorted(n for n in named if not os.path.exists(os.path.join(pkgdir, n + ".confpkg")))
print(f"# named by {tag} base.conf: {len(named)}; present with the recipe of the tag: {ok}; others: {bad}; named but missing: {missing}")
