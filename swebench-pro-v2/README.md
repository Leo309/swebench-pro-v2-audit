# Executing the doubt: an agent pipeline that audits SWE-bench Pro V2 for over-strict tests

Part of a series, see the [repository front page](../README.md). Run the commands below from this directory.

**Write-up: [Running the doubt: auditing SWE-bench Pro V2 with a four-agent pipeline](ARTICLE.md)** (design, results, what went wrong, earlier work)

A coding benchmark task is unfair when its hidden tests reject a patch that does
everything the task description asks for. Earlier audits of SWE-bench Pro flagged
such tasks by having a language model *read* them. This project goes one step
further and *runs* the evidence: for each suspected task it writes a second,
spec-compliant patch, shows in the official Docker image that the hidden tests
reject it, and then shows that changing only the one unstated detail makes it pass.

Target: SWE-bench Pro V2 (642 tasks, `scaleapi/SWE-bench_Pro-os`, `v2/tasks/`).

## Result (run of 2026-12-20, all 642 tasks)

| stage | count |
|---|---|
| tasks read by the scout | 642 |
| flagged for execution (scout confidence 2 or 3) | 40 |
| alternative patch also passed, or no legitimate alternative existed (suspicion refuted by execution) | 15 |
| environment broken (gold patch fails here: required test needs a live third-party website) | 1 |
| gold passes, alternative fails, minimal fix passes (candidates) | 24 |
| reviewer verdict CONFIRMED | 10 |
| reviewer verdict WEAK (real, but repo convention makes the detail guessable) | 11 |
| reviewer verdict REFUTED (the alternative patch was actually wrong) | 3 |

So 10 of 642 tasks (1.6%) passed the first review, and another 11 (1.7%) show a milder form.
Per-task evidence is in `runs/RESULTS_TABLE.md` and `runs/<task>/`.

**After a second, stricter review** (`runs/SECOND_REVIEW.md`: fresh reviewer, default to reject,
all three runs repeated) of the 8 confirmed tasks nobody had reported before:

- all 8 reproduced (gold 1, alternative 0, minimal fix 1);
- 1 is a hard finding: `navidrome-69e0a266` (the graded spec reads a correct 15x15 PNG back through an
  internal helper that rejects inputs under 512 bytes);
- 7 are true but low impact: the test needs an unstated name or shape, but it is the one most solvers
  would pick by default. That "most solvers" is the reviewer's estimate, not a measurement.

The honest headline is therefore small: V2's rewrite removed most over-strict tests, and what is left
is one clear case plus a handful of naming gaps. This is a lower bound, because only tasks the scout
flagged were executed. Both were reported to the maintainers on 2026-12-20: [issue 144](https://github.com/scaleapi/SWE-bench_Pro-os/issues/144) (navidrome-69e0a266) and [issue 145](https://github.com/scaleapi/SWE-bench_Pro-os/issues/145) (the seven minor tasks). The texts are in `reports/`.

Scout precision: of 8 tasks at confidence 3, 4 were confirmed and 1 weak; of 32 at
confidence 2, 6 were confirmed and 10 weak. Reading alone over-flags by about 4x,
which is the reason to execute.

## The four roles

| role | what it does | runs as |
|---|---|---|
| Scout | reads instruction, hidden tests and gold patch; lists details the tests need but the text does not state; scores 0-3 | small model, 10 tasks per call |
| Patcher | writes an independent spec-compliant patch (`alt.patch`) that differs in the suspected detail, runs gold / alt / alt_fixed | strong model, one task per call |
| Runner | applies a patch in the task's official image and runs the official verifier; no model involved | `pipeline/run_eval.py` |
| Reviewer | tries to refute the candidate: is alt really complete, is the detail stated or forced by the repo, is alt a reasonable design, is the alt/alt_fixed diff minimal | strongest model, fresh context, does not see the scout's notes |

A task counts as CONFIRMED only if: gold reward 1, alt reward 0, alt_fixed reward 1
(where alt_fixed differs from alt only in the unstated detail), and the reviewer agrees.

## Layout

```
pipeline/run_eval.py      runner (docker, official verifier, result.json)
pipeline/fetch_src.sh     export the repo at the base commit from a task image
../common/setup_env.sh    start dockerd and a proxy forwarder (sandbox-specific; `bash ../common/setup_env.sh .`)
pipeline/status.py        tallies and to-do lists from runs/
prompts/{scout,patcher,reviewer,second_review}.md   role prompts
runs/<task>/scout.json, patcher.json, review.json, alt.patch, alt_fixed.patch, eval/*/result.json
runs/RESULTS_TABLE.md     one line per executed task
runs/SECOND_REVIEW.md     strict second review of 8 tasks (review2.json, eval2/ per task)
runs/_batches/            task id lists used for the scout batches
reports/                  the two issues as filed
```

## Reproducing one finding

```
git clone https://github.com/scaleapi/SWE-bench_Pro-os
export SBP_ROOT=$PWD/SWE-bench_Pro-os
T=instance_future-architect__vuls-7eb77f5b5127c847481bcf600b4dca2b7a85cf3e
python3 pipeline/run_eval.py --task $T --patch gold                     --out /tmp/e/gold
python3 pipeline/run_eval.py --task $T --patch runs/$T/alt.patch        --out /tmp/e/alt
python3 pipeline/run_eval.py --task $T --patch runs/$T/alt_fixed.patch  --out /tmp/e/fixed
```

Expected rewards: 1, 0, 1. Images are 2-18 GB each.

## Related work

Running an alternative patch is not new; this is a systematic follow-up on V2.

- kimjune01/swebench-pro-audit (June 2026): determinacy audit of 728 v1 tasks, mostly by text search; 5 cases with an executed alternative patch.
- OpenAI, "Separating signal from noise in coding evaluations" (July 2026): about 30% of the 731 v1 tasks judged broken by a pipeline plus human review; no task list.
- scaleapi/SWE-bench_Pro-os issue 131 (Nov 2026): one V2 task with gold / empty / literal-reading patches run in the official image.
- Issues 135 and 139 (Nov, Dec 2026): 5 and 18 tasks whose tests call function names the text never gives, found by script and reading.
- Issue 121 (Sept 2026): vuls-457a3a96, reading only. Our execution result on that task differs (see RESULTS_TABLE).
- STCG (arXiv 2611.31839) and the V2 paper (arXiv 2610.24206): LLM judges and blind re-implementation; no alternative-patch runs on Pro.

Overlap: flipt-e50808c0 and teleport-a95b3ae0 are listed in issues 135/139 for a different unstated detail. The other eight confirmed task ids had no match in that repository's issues or pull requests on 2026-12-20.

## Limits

- Lower bound only: tasks the scout scored 0 or 1 (602 of 642) were never executed.
- The alternative patches were written by a model that had seen the gold patch, so
  they show that a compliant-but-rejected solution *exists*, not how often a real
  agent would write one. No leaderboard scores were recomputed.
- CONFIRMED versus WEAK is a judgment by one reviewer model; the execution facts are not.
- One run, no repeat for flakiness beyond the gold / alt / alt_fixed triple.
- The alternative patches are derived from the upstream projects' code and remain under those projects' licenses.
- Scout, patcher and reviewer are Claude models, run as subagents of a Claude Code session.

## License and use of AI

Pipeline code, prompts and reports: MIT (see [LICENSE](../LICENSE)). Patches under `runs/` are derived from the upstream projects and stay under those projects' licenses.

This audit was carried out with Claude models (Anthropic) acting as scout, patcher and reviewer inside a Claude Code session, directed by the author. All checking of patches, logs and quoted issue text was done by AI models; the author did not independently verify them by hand.
