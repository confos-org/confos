#!/usr/bin/env python3
# Check that every package a recipe needs comes earlier in recipes/ORDER. Usage: check-order.py TREE
# SPDX-License-Identifier: MIT
import os, sys
tree = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
order = [l.strip() for l in open(os.path.join(tree, "recipes/ORDER")) if l.strip() and not l.startswith("#")]
pos = {n: i for i, n in enumerate(order)}
bad = 0
for n in order:
    for line in open(os.path.join(tree, "recipes", n + ".recipe")):
        if line.startswith("build:"):
            break
        if line.startswith("needs:"):
            for d in line.split()[1:]:
                if pos.get(d, len(order)) > pos[n]:
                    print(f"recipes/ORDER: {n} needs {d}, which comes later or not at all")
                    bad += 1
print("order: ok" if not bad else f"order: {bad} problems")
sys.exit(1 if bad else 0)
