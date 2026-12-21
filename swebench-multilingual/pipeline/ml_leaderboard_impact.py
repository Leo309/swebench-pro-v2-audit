#!/usr/bin/env python3
"""Leaderboard impact of removing flagged tasks.
Reads SWE-bench/experiments evaluation/multilingual/*/per_instance_details.json (path as argv[1]),
writes runs/LEADERBOARD_IMPACT.md. A task missing from a submission counts as unresolved, as on the leaderboard."""
import json, sys, glob, os, re
exp = sys.argv[1] if len(sys.argv) > 1 else 'exp/evaluation/multilingual'
ALL = sorted(json.load(open('runs/leaderboard_resolves.json'))['resolves'])
F27 = ['prometheus__prometheus-10633','jekyll__jekyll-8771','jekyll__jekyll-8761','fmtlib__fmt-3863','gin-gonic__gin-3820','redis__redis-11279','phpoffice__phpspreadsheet-3570','rubocop__rubocop-13560','hashicorp__terraform-35543','google__gson-2158','rubocop__rubocop-13687','axios__axios-6539','gin-gonic__gin-3227','caddyserver__caddy-5404','caddyserver__caddy-5761','facebook__docusaurus-8927','fastlane__fastlane-20642','php-cs-fixer__php-cs-fixer-7875','vuejs__core-11899','phpoffice__phpspreadsheet-3659','briannesbitt__carbon-3041','babel__babel-15649','rubocop__rubocop-13627','facebook__docusaurus-9183','tokio-rs__axum-1730','google__gson-2479','redis__redis-11734']
F12 = F27[:12]
F9 = [t for t in F12 if t not in ('gin-gonic__gin-3820','rubocop__rubocop-13560','phpoffice__phpspreadsheet-3570')]
A3 = F27[:3]
F23 = [t for t in F27 if t not in ('phpoffice__phpspreadsheet-3570','gin-gonic__gin-3820','rubocop__rubocop-13560','tokio-rs__axum-1730')]
SETS = [('all 27 flagged', F27), ('23 confirmed by a second model', F23), ('12 firm', F12), ('9 agreed by a second model', F9), ('3 of kind A only', A3)]
subs = {}
for d in sorted(glob.glob(exp + '/*/')):
    det = json.load(open(d + 'per_instance_details.json'))
    m = re.search(r'^\s*name:\s*(.+)$', open(d + 'metadata.yaml').read(), re.M)
    subs[m.group(1).strip()] = (det, len(det))
assert len(ALL) == 300 and len(subs) == 14
def score(det, tasks): return 100.0 * sum(1 for t in tasks if det.get(t, {}).get('resolved')) / len(tasks)
def ranks(sc):
    order = sorted(sc, key=lambda k: -sc[k]); return {k: 1 + sum(1 for j in sc if sc[j] > sc[k] + 1e-9) for k in order}
base = {n: score(d, ALL) for n, (d, _) in subs.items()}; rb = ranks(base)
out = ['# Leaderboard impact of removing flagged tasks', '',
       'Source: the 14 submissions under `evaluation/multilingual` in SWE-bench/experiments (all mini-SWE-agent, single attempt). Scores are percent resolved; a task missing from a submission counts as unresolved. "Removed" drops the tasks from numerator and denominator.', '']
summ = []
for label, S in SETS:
    keep = [t for t in ALL if t not in S]
    new = {n: score(d, keep) for n, (d, _) in subs.items()}; rn = ranks(new)
    out += [f'## Removing {label} ({len(S)} tasks, {len(keep)} left)', '', '| model | tasks submitted | score on 300 | rank | resolved in removed set | score after | change | rank after |', '|---|---|---|---|---|---|---|---|']
    for n in sorted(subs, key=lambda k: -base[k]):
        d, c = subs[n]; r = sum(1 for t in S if d.get(t, {}).get('resolved'))
        out.append(f'| {n} | {c} | {base[n]:.1f} | {rb[n]} | {r}/{len(S)} | {new[n]:.1f} | {new[n]-base[n]:+.1f} | {rn[n]} |')
    dl = [new[n] - base[n] for n in subs]
    order_b = sorted(subs, key=lambda k: -base[k]); order_n = sorted(subs, key=lambda k: -new[k])
    swaps = sum(1 for i in range(14) for j in range(i + 1, 14) if (base[order_b[i]] - base[order_b[j]]) * (new[order_b[i]] - new[order_b[j]]) < 0)
    moved = [n for n in subs if rb[n] != rn[n]]
    out += ['', f'Change in score: min {min(dl):+.1f}, max {max(dl):+.1f}, mean {sum(dl)/14:+.1f} points; spread between models {max(dl)-min(dl):.1f}. Pairs of models whose order flips: {swaps} of 91. Models whose rank changes: {", ".join(moved) if moved else "none"}.', '']
    summ.append((label, min(dl), max(dl), sum(dl)/14, swaps, moved))
top = max(base.values()); se = (top * (100 - top) / 300) ** 0.5
out += ['## Scale', '', f'For comparison, the binomial standard error of a single score near {top:.0f}% on 300 tasks is about {se:.1f} points, before any run-to-run variance of the agent.']
open('runs/LEADERBOARD_IMPACT.md', 'w').write('\n'.join(out) + '\n')
for s in summ: print(s)
print({n: (round(base[n],1), rb[n]) for n in sorted(base, key=lambda k:-base[k])})
