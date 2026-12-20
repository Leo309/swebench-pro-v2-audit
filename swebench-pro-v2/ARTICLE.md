# Running the doubt: auditing SWE-bench Pro V2 with a four-agent pipeline

Hao Li · 20 December 2026

## Summary

Ten of the 642 tasks in SWE-bench Pro V2 have a hidden test that rejects a patch which does everything the task description asks, but only one of them is a hard finding. A second, stricter review kept navidrome-69e0a266 and rated seven others as true but low impact, because the unstated name is the one most solvers would pick anyway. The remaining two had already been reported by others for a different detail. Each of the ten is backed by three runs in the task’s official Docker image: the reference patch passes, an independent compliant patch fails, and the same patch passes once a single unstated detail is changed. Eleven more tasks show a milder form of the same problem.

The audit was run by four cooperating roles: a scout that reads, a patcher that writes the alternative patch, a runner that executes, and a reviewer that tries to knock the finding down. The whole benchmark was covered in one day, in a cloud container, on a consumer subscription.

Numbers are from the run of 20 December 2026. The findings were reported to the maintainers the same day as [issue 144](https://github.com/scaleapi/SWE-bench_Pro-os/issues/144) and [issue 145](https://github.com/scaleapi/SWE-bench_Pro-os/issues/145). Code and per-task evidence are at [Leo309/swebench-pro-v2-audit](https://github.com/Leo309/swebench-pro-v2-audit).

## Why reading is not enough

A coding benchmark gives an agent a task description and grades the patch with hidden tests. If a test depends on something the description never states, such as a private field name, a correct patch can score zero. The benchmark then measures luck in guessing, not skill.

SWE-bench Pro V2 (September 2026, 642 tasks) was built to fix this. Its authors rewrote 529 task descriptions so that each tested behaviour can be traced to the text ([arXiv 2610.24206](https://arxiv.org/abs/2610.24206)). A separate study had language-model judges read the 731 tasks of version 1 and flagged about 35% as over-specified ([arXiv 2611.31839](https://arxiv.org/abs/2611.31839)). Neither ran an alternative patch against the Pro tests.

Reading produces suspicion, and suspicion is often wrong. In this run, 15 of the 40 tasks that looked suspicious on paper turned out fine once a second patch was actually executed. The only convincing evidence is a patch that complies and still fails.

## Earlier work this builds on

Running an alternative patch is not a new idea, and this audit is a follow-up, not a first.

| Work | Date | Scope | Method |
| --- | --- | --- | --- |
| [kimjune01/swebench-pro-audit](https://github.com/kimjune01/swebench-pro-audit) | June 2026 | 728 tasks of version 1 | Mostly text search against the base commit. Five cases have an alternative patch that the official grader fails. |
| [OpenAI audit](https://openai.com/index/separating-signal-from-noise-coding-evaluations/) | July 2026 | 731 tasks of version 1 | Automated pipeline plus five human reviewers. About 30% judged broken. No task list published. |
| [Issue 131](https://github.com/scaleapi/SWE-bench_Pro-os/issues/131) in the official repository | Nov 2026 | One V2 task | Reference, empty and literal-reading patches run in the official V2 image, plus agent runs. |
| [Issue 135](https://github.com/scaleapi/SWE-bench_Pro-os/issues/135) and [issue 139](https://github.com/scaleapi/SWE-bench_Pro-os/issues/139) | Nov and Dec 2026 | 5 and 18 tasks | A script and a reader find function names the tests call that the text never gives. Not executed on the real repositories. |
| [Issue 121](https://github.com/scaleapi/SWE-bench_Pro-os/issues/121) | Sept 2026 | One V2 task | Reading only. |

Overlap with the ten confirmed tasks here: two of them, flipt-e50808c0 and teleport-a95b3ae0, appear in issues 135 and 139, but for a different unstated detail (a function name there, a nil-interface crash and a constant name here). The other eight task ids return no match in the official repository’s issues and pull requests as of 20 December 2026.

What this audit adds is coverage and a control: every V2 task was read, every flagged task was executed, and every finding has a third run that isolates the one deciding detail.

## Pipeline design

Each role has one job, a fixed output file, and a different model sized to the job.

| Role | Job | Model | Cost per task |
| --- | --- | --- | --- |
| Scout | Reads the description, hidden tests and reference patch. Lists details the tests need that the text does not state. Scores 0 to 3. | Claude Sonnet, ten tasks per call | about 15k tokens |
| Patcher | Writes its own compliant patch that differs in the suspected detail, then a second version with only that detail changed. | Claude Opus | about 75k tokens |
| Runner | Applies a patch in the official image and runs the official verifier. | No model, a Python script | 1 to 10 minutes |
| Reviewer | Starts fresh, does not see the scout’s notes, and tries to refute the finding. | Claude Fable | about 78k tokens |

A task is confirmed only when all four of these hold:

1. The reference patch scores 1. This proves the environment works.
2. The alternative patch scores 0.
3. The alternative with only the unstated detail changed scores 1. This proves that detail, and nothing else, decides the grade.
4. The reviewer agrees that the alternative meets every stated requirement, that the detail is neither stated nor forced by the repository, and that the alternative is a design a reasonable engineer could choose.

The third run is the part I would keep in any future audit. Without it, a failing alternative could be failing for a reason nobody noticed.

## Results

Of 642 tasks, 40 were executed, 24 produced the pass / fail / pass pattern, and 10 survived review.

| Stage | Tasks |
| --- | --- |
| Read by the scout | 642 |
| Flagged for execution (score 2 or 3) | 40 |
| Suspicion refuted by execution | 15 |
| Environment broken (a required test needs a live third-party website) | 1 |
| Reference passes, alternative fails, minimal fix passes | 24 |
| Reviewer: confirmed | 10 |
| Reviewer: weak (real, but the repository’s conventions make the detail easy to guess) | 11 |
| Reviewer: refuted (the alternative patch was actually wrong) | 3 |

The ten confirmed tasks:

| Task | What the hidden test needs that the description never says |
| --- | --- |
| flipt-c188284f | Two exported constant names, `AuthenticationTypeStatic` and `AuthenticationTypeAWSECR`. Only their string values are given. |
| flipt-b22f5f02 | A new public method named `Copy`. The description says no new interfaces are introduced. |
| flipt-b4bb5e13 | A private struct field named `manifestVersion`, read directly by the test. |
| flipt-e50808c0 | The test’s fake objects embed a nil interface, so any code that calls the interface’s own `String()` method crashes. 22 of 23 tests fail. |
| teleport-a95b3ae0 | A private constant named `kubeClusterEnvVar`. Any other name fails to compile and loses all 53 tests. |
| qutebrowser-1943fa07 | A private handler named `_on_pinned_changed`, called by name from the test. |
| openlibrary-7cbfb812 | The test replaces the database with a fake that only works if the query’s bind variables have two specific names. |
| navidrome-69e0a266 | The test reads the result through an internal helper that rejects streams under 512 bytes. A correct 15x15 PNG is smaller. |
| navidrome-677d9947 | The handler must crash when a dependency is nil. Returning a clean error fails the test. |
| vuls-7eb77f5b | An empty result must be a non-nil empty slice. The idiomatic Go nil slice has length zero and is rejected. |

Five of the ten are unstated names. In a compiled language one such name breaks the build of the whole test package, so the patch loses every test at once.

The scout’s hit rate shows why execution matters. At score 3, four of eight tasks were confirmed. At score 2, six of thirty-two were. A judge that only reads would have reported roughly four times as many defects as the evidence supports.

A second review then re-ran all three patches for the eight confirmed tasks nobody had reported, with a fresh reviewer told to reject by default. All eight reproduced. One was kept as a hard finding (navidrome-69e0a266) and seven were rated low impact. The rating rests on the reviewer’s estimate that most solvers would guess the expected name; that was not measured with real agent runs. The plain reading is that the V2 rewrite worked: what remains is one clear case and a handful of naming gaps.

Two other defects surfaced that are not over-strict tests. In flipt-5aef5a14 a required test connects to a public website, so the reference patch itself fails in an offline grader. In qutebrowser-cf06f4e3 one requirement says three messages are emitted while the tests expect two.

## What went wrong and what it taught

- **A failing alternative is not yet evidence.** Three of the 24 candidates passed all three runs and were still refuted, because the alternative patch had a real bug or missed a stated requirement. The three runs prove which detail decides the grade. Only the adversarial reviewer checks whether that detail was fair to demand.
- **The patcher is too eager to please.** Asked to break a test, a model will write a contrived patch. The prompt now tells it to write the patch it would honestly ship, and the reviewer scores reasonableness separately. Eleven findings were downgraded to weak on that score.
- **Conventions count as specification.** Many apparent gaps vanish once you look at sibling files. If twenty neighbouring modules do it one way, a test that expects that way is fair. The scout cannot see the repository, so this check had to live in the patcher and reviewer.
- **Diffs silently dropped new files.** Plain `git diff` omits untracked files, so some alternative patches arrived incomplete and failed for the wrong reason. Staging everything first fixed it.
- **Disk and network were the real bottleneck.** Images are 2 to 18 GB. Five patchers at once filled the disk and two runs died mid-test. The fix was to cap parallel runs and delete images between rounds. A restart also changed the sandbox proxy port and made every container lose network until the forwarder was rebuilt.
- **Infrastructure failures look like findings.** A test that fails because the disk is full is indistinguishable from a test that fails on logic unless the runner records why. The runner records a missing result separately from a score of 0, and the patcher re-runs those instead of counting them.
- **Usage limits shape the design.** One five-hour window covered about 310 scouts, 17 patchers and 8 reviews. Batching ten tasks per scout call and using the smallest model that could do each job made the full benchmark fit in about two windows.

## Limits and next steps

- The count is a lower bound. The 602 tasks the scout scored 0 or 1 were never executed.
- The patcher had seen the reference patch. The findings show that a compliant but rejected solution exists, not how often a real agent would write one. No leaderboard score was recomputed.
- Confirmed versus weak is one reviewer model’s judgment. The three run results per task are facts anyone can reproduce.
- Each run was done once. Flaky tests were not ruled out beyond the three-run pattern.

Next steps under consideration: run the same pipeline on the 731 tasks of version 1 to measure how much the V2 rewrite helped, execute a random sample of low-score tasks to estimate what the scout misses, and measure with real agent runs how often solvers miss the unstated names.

---

Use of AI: the audit was run with Claude models acting as scout, patcher and reviewer inside a Claude Code session, and this write-up was drafted with the same assistance. The author directed the work and filed the reports. Code and evidence: this repository.
