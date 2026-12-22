# Executing the doubt: auditing coding benchmarks for over-strict tests

A coding benchmark task is unfair when its hidden tests reject a patch that does
everything the task description asks for. Most audits flag such tasks by having a language
model *read* them. This project *runs* the evidence. For each suspected task it writes a
second patch that satisfies the task text, shows in the official Docker image that the
hidden tests reject it, and then shows that changing only the one unstated detail makes it
pass:

1. gold patch: passes;
2. alternative patch that follows the task text: fails;
3. the same alternative with only the unstated detail changed: passes.

A strict reviewer then re-runs the three evaluations and tries to refute the finding.

## Results so far

| benchmark | tasks | executed | reproduced (pass / fail / pass) | kept after strict review | reported |
|---|---|---|---|---|---|
| [SWE-bench Pro V2](swebench-pro-v2/README.md) | 642 | 40 | 24 | 1 hard finding, plus 7 true but low-impact naming gaps | [issue 144](https://github.com/scaleapi/SWE-bench_Pro-os/issues/144), [issue 145](https://github.com/scaleapi/SWE-bench_Pro-os/issues/145) |
| [SWE-bench Multilingual](swebench-multilingual/README.md) | 300 | 60 | 54 | 27 (12 firm, 15 where the test grades behaviour the issue never mentions) | not yet |

The two benchmarks come out very differently. Pro V2 rewrote its task descriptions, and
almost nothing is left. In Multilingual, the pipeline flagged 27 of 300 tasks, including 3 where the
graded test or its data ships inside the gold patch, and 15 of the 27 flagged tasks are
resolved by none of the 14 public leaderboard runs (mini-SWE-agent, single attempt, models
released August 2025 to May 2026; newer models are not on that leaderboard).

These counts are what this pipeline flagged, not a measured defect rate: only tasks a
first-pass reader flagged were executed, and "flagged" rests on a model reviewer's judgment
for most entries. For Multilingual, an earlier automated audit (Auto Benchmark Audit,
arXiv 2605.26079) had already flagged 42 tasks, 22 of which are among the 27 here; this
repository adds graded executions for them. The per-benchmark pages give the funnel, the
limits and how to reproduce one finding.

## Layout

```
runs/                    pointers for links in issues filed before the move
common/                  sandbox helpers shared by both audits (docker start, proxy forwarder)
swebench-pro-v2/         pipeline, prompts, per-task evidence, filed reports, write-up
swebench-multilingual/   pipeline, prompts, per-task evidence
```

The four roles are the same in both audits:

| role | what it does |
|---|---|
| Scout | reads task text, hidden tests and gold patch; scores the suspicion 0 to 3 |
| Patcher | writes the alternative patch and runs the three evaluations |
| Runner | the benchmark's official grader in the official image; no model involved |
| Reviewer | fresh context; re-runs the evaluations and tries to refute the finding |

## License and use of AI

Pipeline code, prompts and reports: MIT (see LICENSE). Patches under `runs/` are derived from
the upstream projects and stay under those projects' licenses.

These audits were carried out with Claude models (Anthropic) acting as scout, patcher and
reviewer inside a Claude Code session, directed by the author. All checking of patches, logs and quoted issue text was done by AI models; the author did not independently verify them by hand.
