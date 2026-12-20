#!/usr/bin/env python3
"""Rebuild runs/RESULTS_TABLE.md and print tallies from runs/<id>/{scout,patcher,review}.json."""
import json, os, glob, statistics, collections

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
os.chdir(ROOT)
lb = json.load(open("runs/leaderboard_resolves.json"))
res, n = lb["resolves"], lb["n_submissions"]


def load(p):
    try:
        return json.load(open(p))
    except Exception:
        return {}


rows = []
for d in sorted(glob.glob("runs/*__*")):
    i = os.path.basename(d)
    p = load(f"{d}/patcher.json")
    if not p:
        continue
    s, r = load(f"{d}/scout.json"), load(f"{d}/review.json")
    verdict = r.get("verdict") or ("(not reviewed)" if p.get("outcome") in ("CANDIDATE", "GOLD_ONLY_TEST") else "-")
    line = r.get("one_line") or p.get("one_line") or p.get("summary") or ""
    rows.append((i, s.get("best_confidence", s.get("confidence", s.get("max_confidence", ""))), p.get("outcome"), verdict,
                 r.get("category", ""), res.get(i, ""), " ".join(str(line).split()).replace("|", "\\|")))

order = {"HARD": 0, "(not reviewed)": 1, "MINOR": 2, "DROP": 3, "-": 4}
rows.sort(key=lambda x: (order.get(x[3], 5), x[0]))
with open("runs/RESULTS_TABLE.md", "w") as f:
    f.write("# SWE-bench Multilingual: executed tasks\n\n"
            "Columns: scout confidence; patcher outcome (CANDIDATE = gold resolved, alt unresolved, alt_fixed resolved "
            "in the official harness; GOLD_ONLY_TEST = graded test or data ships only in the gold patch); strict "
            "reviewer verdict (re-ran the three evals); category; how many of %d leaderboard submissions "
            "(SWE-bench/experiments, evaluation/multilingual) resolve the task.\n\n" % n)
    f.write("| task | scout | patcher | review | category | leaderboard /%d | one line |\n|---|---|---|---|---|---|---|\n" % n)
    for r in rows:
        f.write("| " + " | ".join(str(x) for x in r) + " |\n")

print("executed:", len(rows))
print("patcher:", dict(collections.Counter(r[2] for r in rows)))
print("review:", dict(collections.Counter(r[3] for r in rows)))
for v in ("HARD", "MINOR", "DROP"):
    xs = [r[5] for r in rows if r[3] == v and r[5] != ""]
    if xs:
        print(v, "n", len(xs), "mean resolves %.2f" % statistics.mean(xs), "zero", sum(x == 0 for x in xs))
hard = {r[0] for r in rows if r[3] in ("HARD", "(not reviewed)")}
flag = [res[i] for i in hard if i in res]
rest = [v for k, v in res.items() if k not in hard]
print("HARD+gold-only n", len(flag), "mean %.2f" % statistics.mean(flag), "zero", sum(x == 0 for x in flag))
print("others n", len(rest), "mean %.2f" % statistics.mean(rest), "zero", sum(x == 0 for x in rest))
print("all zero-resolve tasks:", sum(v == 0 for v in res.values()))
