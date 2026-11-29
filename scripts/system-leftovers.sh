#!/bin/bash
# SPDX-License-Identifier: MIT
# Print every path of the system partition of a running ConfOS that the declaration in force does
# not bring (INTERFACE.md section 7), and the paths it brings that are missing. Prints nothing else
# but the counts. Runs on any computer with ssh and python3.
# Usage: system-leftovers.sh SSH-DESTINATION [SSH-OPTION...]   (an account that can read /system)
set -euo pipefail
dest=$1; shift
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
ssh "$@" "$dest" 'cat /etc/confos/system.json' > "$t/record.json"
ssh "$@" "$dest" 'cd /system && find . -mindepth 1 | sort' > "$t/paths"
python3 -I - "$t/record.json" "$t/paths" <<'PY'
import json, sys
rec = json.load(open(sys.argv[1]))
paths = [p[2:] for p in open(sys.argv[2]).read().split("\n") if p]
want = {"boot.cfg", "state", "state/applied", "generations", "generations/" + rec["generation"],
        "packages", "sources", *("packages/" + n for n in rec["packages"]), *("sources/" + n for n in rec["sources"])}
tree = rec["tree"]
want.add(tree)
if tree != "tree":
    want.add("trees")
extra = [p for p in paths if p not in want and not p.startswith(("generations/%s/" % rec["generation"], tree + "/"))]
missing = sorted(want - set(paths))
for p in extra:
    print("UNBROUGHT /system/" + p)
for p in missing:
    print("MISSING /system/" + p)
print(f"generation {rec['generation']} packages {len(rec['packages'])} tree {tree} sources {len(rec['sources'])}: "
      f"{len(extra)} unbrought, {len(missing)} missing")
PY
