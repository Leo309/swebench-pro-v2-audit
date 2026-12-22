# SWE-bench Multilingual: over-strict hidden tests, checked by execution

Part of a series, see the [repository front page](../README.md). Run the commands below from this directory.

Target: [SWE-bench/SWE-bench_Multilingual](https://huggingface.co/datasets/SWE-bench/SWE-bench_Multilingual)
(300 tasks, 9 languages, dataset revision 846e647). Grading: the official
`swebench.harness.run_evaluation`, official Docker Hub images, unmodified eval scripts.

The method is the same as for SWE-bench Pro V2: a scout reads every task, a patcher writes a
second patch that fixes the issue as written and runs three evaluations, and a reviewer
re-runs them and tries to refute the finding. The reviewer starts from rejection: a finding
is kept only if a picky maintainer could not dismiss it in one sentence.

A task is flagged only if

1. the gold patch is graded resolved,
2. an alternative patch that fixes the issue as written is graded unresolved,
3. the same alternative with only the unstated detail changed is graded resolved,

and the reviewer keeps it.

## Result (run of 2026-12-20, all 300 tasks)

| stage | count |
|---|---|
| tasks read by the scout | 300 |
| scout confidence 3 / 2 / 1 / 0 | 17 / 41 / 82 / 160 |
| executed (all 58 at confidence 3 or 2, one pilot task at confidence 1, one from a static scan) | 60 |
| gold resolved, alternative unresolved, fixed alternative resolved | 53 |
| gold-only-test control (gold without its own test file is unresolved) | 1 |
| refuted by execution | 5 |
| environment broken (the sandbox has no IPv6, so gold fails here) | 1 |
| reviewer HARD (defect stands) | 26, plus `jekyll__jekyll-8761`, which was run directly and had no reviewer |
| reviewer MINOR (true, but the detail is what the repository's conventions point to) | 22 |
| reviewer DROP (the failing alternative did not really fix the issue) | 5 |

So this pipeline flagged 27 of 300 tasks. Per-task lines are in `runs/RESULTS_TABLE.md`, evidence in `runs/<task>/`.

The 27 fall into four kinds, from least to most dependent on judgment:

| kind | tasks | ids |
|---|---|---|
| A. The graded test, or the data it needs, is added by the gold patch and not by the test patch, so the reference library fix alone is graded unresolved | 3 | prometheus-10633, jekyll-8771, jekyll-8761 |
| B. The test asserts the opposite of what the issue states or shows | 6 | fmt-3863, gin-3820, redis-11279, phpspreadsheet-3570, rubocop-13560, terraform-35543 |
| C. The issue explicitly allows two outcomes and the test accepts one | 3 | gson-2158, rubocop-13687, axios-6539 |
| D. The test grades behaviour the issue never mentions | 15 | gin-3227, caddy-5404, caddy-5761, docusaurus-8927, fastlane-20642, php-cs-fixer-7875, vuejs core-11899, phpspreadsheet-3659, carbon-3041, babel-15649, rubocop-13627, docusaurus-9183, axum-1730, gson-2479, redis-11734 |

Kinds A to C (12 tasks) are the firm part. Kind D is the most open to dispute and is still
being checked task by task against the issue text. Nothing has been reported to the
SWE-bench maintainers yet.

## Leaderboard cross-check

The 14 Multilingual submissions in `SWE-bench/experiments` (`evaluation/multilingual`)
publish per-task results (`runs/leaderboard_resolves.json`). They were not given to the
scout, the patcher or the reviewer.

| group | tasks | mean submissions resolving (of 14) | median | resolved by none |
|---|---|---|---|---|
| flagged | 27 | 1.7 | 0 | 15 |
| reproduced but minor | 22 | 4.5 | 3.5 | 5 |
| dropped by the reviewer or refuted by execution | 10 | 5.8 | 5.5 | 1 |
| not executed | 240 | 10.6 | 12 | 7 |

All 14 are mini-SWE-agent runs with a single attempt, 13 submitted in February 2026 and one in September 2026, on models released between August 2025 and May 2026 (Claude 4.5 Haiku, Sonnet and Opus, Claude 4.6 Opus, GPT 5 mini, GPT 5.2, GPT 5.2 Codex, Gemini 3 Flash and Pro, Gemini 3.5 Flash, DeepSeek V3.2, GLM 5, Kimi K2.5, MiniMax M2.5). No newer model is on that leaderboard, so "resolved by none" means none of these 14 runs, not that no model can pass. Two submissions cover fewer than 300 tasks (297 and 264); a missing task counts as unresolved, which affects 3 of the 15 zero-resolve tasks for one submission each.

29 tasks in the benchmark are resolved by none of the 14; 15 of them are flagged here.
This supports the verdicts but does not prove them: the scout picked tasks whose tests look
demanding, and demanding tests are harder to pass whether or not they are fair.

## Reproducing one finding

```
git clone https://github.com/SWE-bench/SWE-bench && python3 -m venv venv && venv/bin/pip install -e SWE-bench
python3 pipeline/ml_download.py          # data/multilingual.json, 300 rows
T=gin-gonic__gin-3820
python3 pipeline/ml_eval.py --task $T --patch gold                    --out /tmp/e/gold
python3 pipeline/ml_eval.py --task $T --patch runs/$T/alt.patch       --out /tmp/e/alt
python3 pipeline/ml_eval.py --task $T --patch runs/$T/alt_fixed.patch --out /tmp/e/fixed
```

Expected `resolved`: true, false, true. Images are about 1 GB each and an evaluation
usually takes under a minute.

## Layout

```
pipeline/ml_download.py   fetch the dataset
pipeline/ml_prepare.py    write tasks/<id>/ files for the model roles
pipeline/ml_eval.py       runner: official harness, result.json
pipeline/ml_fetch_src.sh  export the repo at the base commit from a task image
pipeline/ml_table.py      rebuild runs/RESULTS_TABLE.md and print the tallies
prompts/ml_{scout,patcher,reviewer}.md   role prompts
runs/<task>/scout.json, patcher.json, review.json, alt.patch, alt_fixed.patch,
            eval/ (patcher's runs), eval2/ (reviewer's re-runs)
runs/_batches/, pilot_ids.json, batch3_ids.json   task id lists used along the way
../common/setup_env.sh    start dockerd and a proxy forwarder (sandbox-specific)
```

## Limits

- Coverage: 240 of the 242 tasks the scout scored 0 or 1 were not executed, so the count says what this pipeline flagged, not how many tasks are defective.
- A second model (GPT Astra 6.3, read-only review) agreed the defect is real for 23 of the 27; it disagreed on `phpoffice__phpspreadsheet-3570` and would not report `gin-gonic__gin-3820`, `rubocop__rubocop-13560` or `tokio-rs__axum-1730` as worded.
- HARD / MINOR / DROP is a judgment by one reviewer model per task; the execution facts are
  not. About a dozen HARD entries were also re-read against the raw issue text in a second pass by the AI session that ran the audit, not by a person.
- The alternative patches were written by a model that had seen the gold patch, so they show
  that a compliant-but-rejected solution exists, not how often a real agent writes one.
- Weaker flagged entries: `redis__redis-11734` (the issue's own reproduction already passes
  at the base commit), `tokio-rs__axum-1730`, `facebook__docusaurus-9183`, and the three of
  kind C, where the accepted outcome is one the issue itself mentions.
- `fluent__fluentd-4311`: the reviewer reported its verdict (MINOR) but left no record; its
  `review.json` was rebuilt from that report. The re-runs in `eval2/` are the reviewer's own.
- Java tasks: the sandbox proxy's CA certificate was imported into the image's JDK trust
  store so Maven could download a plugin at test time; `/testbed` was verified unchanged.
- `fluent__fluentd-3641` could not be tested (no IPv6 in the sandbox).
- Harness behaviours seen: eval scripts chain test commands with `&&`, so later tests show
  as failed when they never ran; RSpec examples with the same name share one FAIL_TO_PASS
  entry; Cucumber scenarios are identified by line number; a failed build is reported as
  `patch_applied: false`.
- One run per patch, no repeat for flakiness beyond the reviewer's re-run of each triple.
- Prior work: Auto Benchmark Audit (Wang et al., arXiv 2605.26079; per-task page at
  https://autobenchaudit.com/benchmark/swe_bench_multilingual) audited this benchmark before
  this work and flags 42 of the 300 tasks. 22 of the 27 tasks flagged here are on that list
  (`runs/aba_2605.26079_flagged.json`, read from the page on 2026-12-21); the five that are
  not are `babel__babel-15649`, `fastlane__fastlane-20642`, `gin-gonic__gin-3820`,
  `hashicorp__terraform-35543` and `rubocop__rubocop-13687`. What this repository adds is
  the graded executions (gold, alternative, alternative with one detail changed) and the
  closed-book solve check. An earlier version of this page said no such audit had been
  found; that was wrong. No report of these tasks was found in the SWE-bench or
  SWE-bench/experiments issue trackers on 2026-12-20 (X and Chinese-language sources were
  not searched).

## License and use of AI

Pipeline code and prompts: MIT (see [LICENSE](../LICENSE)). Patches under `runs/` are derived
from the upstream projects and stay under those projects' licenses.

This audit was carried out with Claude models (Anthropic) acting as scout, patcher and
reviewer inside a Claude Code session, directed by the author. All checking of patches, logs and quoted issue text was done by AI models; the author did not independently verify them by hand.

## Closed-book solve check

As a forward check, Claude Fable 5.2 solved the 27 flagged tasks and 27 unflagged control tasks once each from the issue text alone, graded by the official harness: 10 of 27 flagged tasks resolved against 25 of 27 controls, and 15 of the 17 unresolved flagged tasks fail on the same test and assertion as the audit's alternative patch. Details, limits and every patch are in [`closed_book/`](closed_book/).
