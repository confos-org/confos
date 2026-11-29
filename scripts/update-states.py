#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Make the two update states of a release R, for the checks of a system update (two updates of the
# system with a restart after each). Since release 0.80 (base of Linux From Scratch 13.1):
#   R.1 = R with tzdata 2026f instead of 2026c
#   R.2 = R.1 with iana-etc 20261119 instead of 20260805
# (Releases 0.66 to 0.70 used tzdata 2025b -> 2026f and file 5.46 -> 5.48; file 5.48 is now in the base.)
# In each state base-files and confos carry the new release number (os-release, the version of
# confos), so the base line of the declaration changes with it. Each state is a commit on the branch
# updates-R of this repository, tagged R.1 and R.2; its release tree is what `git archive R.1` gives.
# Usage: update-states.py RELEASE SOURCES      (run in this repository; SOURCES is the source archive)
import hashlib, os, re, subprocess, sys, tempfile

STEPS = [  # package, old version, new version, old source, new source, SHA-256 of the new source
    ("tzdata", "2026c", "2026f", "tzdata2026c.tar.gz", "tzdata2026f.tar.gz",
     "01b4a91cec5167ed48c11e8ab78f2048cead78ce94b0cafcad0ae8c5a3044d3d"),
    ("iana-etc", "20260805", "20261119", "iana-etc-20260805.tar.gz", "iana-etc-20261119.tar.gz",
     "e674f0fff7df6b18b3387114b246e184e5413679a874bc28e8bde8ac2cdb2529"),
]


def git(*a, cwd):
    return subprocess.run(["git", *a], cwd=cwd, check=True, capture_output=True, text=True).stdout


def edit(path, pairs):
    s = open(path).read()
    for old, new in pairs:
        if not re.search(old, s, re.M):
            sys.exit(f"{path}: no line matches {old}")
        s = re.sub(old, new, s, flags=re.M)
    open(path, "w").write(s)


def main():
    release, sources = sys.argv[1], os.path.abspath(sys.argv[2])
    repo = git("rev-parse", "--show-toplevel", cwd=".").strip()
    w = tempfile.mkdtemp(prefix="update-states-")
    git("worktree", "add", "--detach", w, release, cwd=repo)
    try:
        git("switch", "-C", f"updates-{release}", cwd=w)
        prev = release
        for i, (name, old, new, oldsrc, newsrc, sha) in enumerate(STEPS, 1):
            state = f"{release}.{i}"
            got = hashlib.sha256(open(os.path.join(sources, newsrc), "rb").read()).hexdigest()
            if got != sha:
                sys.exit(f"{newsrc}: sha256 {got}, expected {sha}")
            p, q = re.escape(prev), re.escape
            edit(f"{w}/files/confos/confos", [(rf'^VERSION = "{p}"$', f'VERSION = "{state}"')])
            edit(f"{w}/files/base-files/etc/os-release", [(rf"^VERSION_ID={p}$", f"VERSION_ID={state}"),
                                                         (rf'^PRETTY_NAME="ConfOS {p}"$', f'PRETTY_NAME="ConfOS {state}"')])
            for r in ("base-files", "confos"):
                edit(f"{w}/recipes/{r}.recipe", [(rf"^version: {p}$", f"version: {state}")])
            edit(f"{w}/recipes/{name}.recipe", [(rf"^version: {q(old)}$", f"version: {new}"),
                                                (rf"^source: {q(oldsrc)} [0-9a-f]{{64}}$", f"source: {newsrc} {sha}")])
            edit(f"{w}/declarations/base.conf", [(rf"\(release {p}\)", f"(release {state})"),
                                                 (rf"^base {p}$", f"base {state}"),
                                                 (rf"^package base-files {p}$", f"package base-files {state}"),
                                                 (rf"^package confos {p}$", f"package confos {state}"),
                                                 (rf"^package {q(name)} {q(old)}$", f"package {name} {new}")])
            subprocess.run([sys.executable, f"{w}/scripts/update-sums.py", sources], check=True,
                           stdout=subprocess.DEVNULL)
            git("commit", "-q", "-a", "-m", f"Update state {state}: {name} {old} -> {new}", cwd=w)
            git("tag", "-f", state, cwd=w)
            print(f"{state}: {name} {old} -> {new}, commit {git('rev-parse', '--short', 'HEAD', cwd=w).strip()}")
            prev = state
    finally:
        git("worktree", "remove", "--force", w, cwd=repo)


if __name__ == "__main__":
    main()
