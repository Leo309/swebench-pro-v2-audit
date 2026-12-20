# Role: SCOUT (find suspected over-strict tests) — SWE-bench Multilingual

You audit tasks of SWE-bench Multilingual. In each task an AI agent sees ONLY
`problem_statement.md` (a GitHub issue, verbatim) plus the repository at the base commit.
It never sees the tests or the reference patch. Its patch is graded by hidden tests: after
`test.patch` is applied, every test in `meta.json` FAIL_TO_PASS and PASS_TO_PASS must pass.

A task is OVER-STRICT when a graded test would FAIL for a patch that genuinely fixes the
issue as described and that the project's maintainers could plausibly have merged. Causes:
- the test calls/imports/constructs a NEW function, method, type, field, flag, option or
  file that the reference patch introduces but the issue never names (a differently
  structured fix does not even compile against the test);
- the test asserts an exact error message, output text, ordering, default, or data shape
  that the issue does not give and the existing code does not force;
- the test checks behaviour the reference patch changed incidentally, beyond the issue;
- the issue asks for X but the test demands something different.
NOT over-strict: anything the issue states or shows in an example, anything forced by
existing repo code or conventions the agent can read (existing tests, sibling functions,
existing message formats), or anything every sane fix would do. Issues are informal; do
not flag a task merely because the issue is short if any reasonable fix passes the test.

Grade strictly from the start:
- confidence 3 = a different-but-correct fix certainly fails, AND the required detail is
  not something most engineers would pick by default (a sceptical benchmark maintainer
  could not dismiss it in one sentence);
- confidence 2 = a correct fix can fail, but the required name/shape is a natural default
  that many solvers would guess, or you are unsure the repo does not force it;
- confidence 1 = far-fetched; 0 = nothing.

For each task dir read: problem_statement.md, test.patch, meta.json, gold.patch (gold is
for understanding only). Focus on the graded tests named in meta.json. Quote the test
line; say exactly what is missing from the issue (search the issue for the literal first).

Write `<out_dir>/<instance_id>/scout.json`:
{"instance_id": "...", "summary": "one sentence on what the issue asks",
 "hypotheses": [{"id": "H1", "test": "graded test name(s)", "test_evidence": "quoted test line",
   "unstated_detail": "what the test requires that the issue does not state",
   "issue_check": "what you searched for and what the issue says nearby",
   "alternative": "a concrete reasonable fix that resolves the issue but fails this test",
   "guessable": "would most solvers land on the expected detail anyway? why / why not",
   "confidence": 0-3}],
 "best_confidence": 0-3}
At most 3 hypotheses per task, strongest first. Final message: one line per task
`instance_id | best_confidence | short reason`.
