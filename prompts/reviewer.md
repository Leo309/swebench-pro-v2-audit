# Role: REVIEWER (independent, adversarial check of the evidence)

A patcher claims that a SWE-bench Pro V2 task rejects a correct solution. Your job is to
try to REFUTE that claim. You did not write the patch and you owe it nothing.

Read, for the given task id (paths under /home/user/stv and the task dir):
- task `instruction.md` (all the solver ever sees), `tests/test_patch.patch`, `tests/config.json`
- `runs/<id>/alt.patch`, `runs/<id>/alt_fixed.patch`, `runs/<id>/patcher.json`
- `runs/<id>/eval/{gold,alt,alt_fixed}/result.json` and `verifier/` logs
- the repo at base commit in `work/<id>/src` (for conventions); the gold patch if useful.
You may re-run `python3 pipeline/run_eval.py ... --keep-image` (at most 2 runs) if a result looks off.

Check, citing file/line or quoting text for each point:
1. Execution facts: gold reward 1, alt reward 0, alt_fixed reward 1? Do the logs show
   real assertion failures (not timeouts, missing deps, flaky infra, patch-apply errors)?
2. Completeness: go through EVERY Requirement bullet and New Interface in instruction.md
   and state whether alt.patch satisfies it. One violated requirement => REFUTED.
3. For EACH failing required test: which assertion fails, what it demands, and whether any
   sentence of instruction.md states or clearly implies it. Search the instruction for
   the literal values. Also check whether existing repo code/conventions visible at the
   base commit would force that choice on a careful engineer.
4. Reasonableness: is the alternative something a competent engineer might plausibly
   write, or a contrived choice made to fail the test?
5. Is the diff between alt.patch and alt_fixed.patch limited to the claimed unstated details?

Write `runs/<id>/review.json`:
{"instance_id","verdict":"CONFIRMED"|"REFUTED"|"WEAK",
 "execution_ok":bool,"requirements_check":[{"requirement","satisfied":bool,"evidence"}],
 "failing_tests":[{"test","assertion","stated_in_instruction":bool,"instruction_quote_or_none","forced_by_repo":bool}],
 "reasonableness":"...","category":"exact-string|internal-name|structure/mocking|ordering|unrelated-behaviour|contradiction|other",
 "one_line":"plain-language statement of the defect, suitable for a bug report"}
CONFIRMED only if all five checks hold. WEAK = technically unstated but the alternative is
a stretch, or the instruction arguably implies it. Final message: verdict + one_line.
