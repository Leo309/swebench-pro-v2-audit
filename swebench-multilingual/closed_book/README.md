# Closed-book solve check

A forward check on the audit: does a current model, given only the issue text, fail the flagged tasks more often than comparable unflagged ones, and does it fail at the point the audit flagged?

- Solver: Claude Fable 5.2 running as a Claude Code subagent with a fresh context. One attempt per task.
- Input: the task's `problem_statement` only. No gold patch, no test patch, no audit material.
- Environment: a container from the official task image, network off, `/testbed/.git` replaced by a single base commit so later upstream commits cannot be read (`bin/prepare.sh`).
- Grading: the official SWE-bench harness, through `../pipeline/ml_eval.py`.
- Tasks: the 27 flagged tasks and 27 unflagged control tasks, 26 of them from the same repository as a flagged task (`selection.json`, seed 20261220).

Result: 10 of 27 flagged tasks resolved, 25 of 27 control tasks resolved. Of the 17 unresolved flagged tasks, 15 fail on the same test and assertion as the audit's alternative patch. Per-task lines are in `RESULTS.md`; each task folder has the solver's patch, its own notes and the harness result.

Limits:

- One attempt per task, so single results are noisy.
- The solver is not mini-SWE-agent; rates are not comparable with the public leaderboard.
- Isolation is network-off plus an instruction to read nothing else, not a hard sandbox.
- The model may remember some upstream fixes from training.
- The control tasks are easier by the leaderboard's measure (mean 10.5 of 14 runs resolve them, against 1.7 for the flagged tasks).
- `PROMPT.md` and `bin/` are kept as they were run and contain the sandbox's absolute paths.
- Three images needed the sandbox proxy's CA certificate added so that test-time downloads worked (the gson tasks through the JDK trust store, `caddyserver__caddy-4943` through the system bundle). The first graded run of `caddyserver__caddy-4943` failed on that download and was repeated after the fix; the gold patch then resolves and the solver patch still does not.
