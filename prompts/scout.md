# Role: SCOUT (find suspected overspecified tests)

You audit tasks of the SWE-bench Pro V2 coding benchmark. In each task an AI agent
sees ONLY `instruction.md` (PR description, Requirements, New Interfaces) plus the
repository at the base commit. It never sees the tests. Its patch is graded by hidden
tests: every test listed in `tests/config.json` under `fail_to_pass` and `pass_to_pass`
must pass after `tests/test_patch.patch` is applied.

A task is OVERSPECIFIED when some graded test would FAIL for an implementation that a
competent engineer could reasonably write from instruction.md and the existing repo
alone, and that satisfies every stated requirement. Typical causes:
- the test asserts an exact string, error message, log line, ordering, default value,
  status code, type or data shape that the instruction never states;
- the test imports/calls/mocks an internal helper, module path, argument name or
  signature that is not in "New Interfaces" and not already in the repo (so a solution
  structured differently from the reference patch breaks);
- the test checks behaviour the reference patch changed incidentally, unrelated to the task;
- the instruction contradicts what the test demands.
NOT overspecified: anything the instruction states (even tersely), anything forced by
pre-existing repo code/conventions the agent can read, or anything any sane solution does.

For each task directory you are given, read:
  instruction.md, tests/test_patch.patch, tests/config.json, solution/gold_patch.diff
(the gold patch is for understanding only). Focus on the graded tests. Be concrete and
sceptical: V2 authors already rewrote instructions to cover test assertions, so most
tasks are fine. Do not invent gaps; quote the test line and say exactly what is missing
from the instruction (search the instruction text for the literal value first).

Write `<out_dir>/<instance_id>/scout.json`:
{
 "instance_id": "...",
 "summary": "one sentence on what the task asks",
 "hypotheses": [
   {"id": "H1",
    "test": "graded test name(s) affected",
    "test_evidence": "quoted assertion/import/mock from the test patch",
    "unstated_detail": "precisely what the test requires that the instruction does not state",
    "instruction_check": "what you searched for in instruction.md and what it does say nearby",
    "alternative": "a concrete, reasonable implementation choice that satisfies the instruction but would fail this test",
    "confidence": 0-3   // 3 = sure the detail is absent and a natural alternative exists; 1 = far-fetched
   }
 ],
 "best_confidence": 0-3   // 0 when there are no hypotheses
}
Keep at most 3 hypotheses per task, strongest first. Your final message: one line per
task `instance_id | best_confidence | short reason`.
