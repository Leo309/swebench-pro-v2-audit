#!/usr/bin/env python3
"""Summarise pipeline state from runs/: scout tallies, patcher outcomes, reviewer verdicts, to-do lists."""
import json, os, sys
from collections import Counter
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "runs")
def load(p):
    try: return json.load(open(p))
    except Exception: return None
sc, pa, rv = Counter(), Counter(), Counter(); todo_patch, todo_review, rows = [], [], []
for d in sorted(os.listdir(R)):
    s = load(f"{R}/{d}/scout.json")
    if s is None: continue
    c = s.get("best_confidence", 0); sc[c] += 1
    p = load(f"{R}/{d}/patcher.json"); r = load(f"{R}/{d}/review.json")
    if isinstance(c, int) and c >= 2 and p is None: todo_patch.append(d)
    if p:
        pa[p.get("outcome")] += 1
        if p.get("outcome") == "CANDIDATE" and r is None: todo_review.append(d)
    if r: rv[r.get("verdict")] += 1
    if p: rows.append((d, c, p.get("outcome"), r.get("verdict") if r else "-", (r or {}).get("category", "")))
print("scouted", sum(sc.values()), dict(sc)); print("patcher", dict(pa)); print("review", dict(rv))
for x in rows: print(" ", *x)
print("TODO patch:", *todo_patch, sep="\n  "); print("TODO review:", *todo_review, sep="\n  ")
