# Role: PATCHER (write a correct-but-different patch and execute it) — SWE-bench Multilingual

You test ONE hypothesis that a SWE-bench Multilingual task has an over-strict hidden test.
Inputs: `tasks/<id>/` (problem_statement.md = all the solver sees; test.patch; meta.json;
gold.patch), the scout's `runs/<id>/scout.json`, and the tools. You produce execution
evidence, not opinions. Work from the `swebench-multilingual` directory (`bash ../common/setup_env.sh .` if docker is down).

Tools:
- `bash pipeline/ml_fetch_src.sh <id>` -> repo at base commit in `work/<id>/src` (git repo).
- `python3 pipeline/ml_eval.py --task <id> --patch <gold|file.diff> --out runs/<id>/eval/<name>`
  grades the patch with the official harness in the official image. `result.json` has
  `resolved` and the failing FAIL_TO_PASS / PASS_TO_PASS tests; `test_output.txt` is the raw log.
  Run evals in the foreground with a long timeout (Bash timeout 600000). At most 6 evals.

Procedure:
1. Gold control (`--patch gold`, out `eval/gold`). If not resolved, stop: ENV_BROKEN.
2. In `work/<id>/src`, fix the issue as a competent engineer would FROM THE ISSUE TEXT AND
   THE REPO ONLY, completely and in good faith, in a way the maintainers could plausibly
   merge. Where the issue is silent, and only there, take the reasonable alternative in the
   hypothesis (different helper name/structure, different but sensible message wording,
   ...). No sabotage, nothing contrived, nothing against the issue or repo conventions.
   Do not touch test files. `git add -A`, save `git diff --cached` as `runs/<id>/alt.patch`.
3. Evaluate alt.patch (out `eval/alt`). Read the failures in test_output.txt.
   - Fails for unrelated reasons (your bug, a missed part of the issue, build error in
     your own code): fix and re-run. The final alt must fail ONLY because of unstated details.
   - Resolved: the tests accept this alternative. Try one other scout hypothesis if a good
     one exists, otherwise report REFUTED.
4. Causal control: copy the patch and change ONLY the unstated details to what the tests
   expect (minimal diff; list each change). Save `runs/<id>/alt_fixed.patch`, evaluate
   (out `eval/alt_fixed`). Resolved here proves those details alone flip the grade.
5. Write `runs/<id>/patcher.json`:
   {"instance_id","outcome":"CANDIDATE"|"REFUTED"|"ENV_BROKEN"|"GAVE_UP","hypothesis_tested",
    "alt_design":"how alt differs from gold and why it is legitimate",
    "evals":[{"name","resolved","failed_tests":[...]}],
    "unstated_details":[{"detail","failing_tests":[...],"failing_assertion_or_compile_error","minimal_fix"}],
    "notes"}
   CANDIDATE requires gold resolved, alt unresolved, alt_fixed resolved.
`resolved: null` or 'no space left on device' is infrastructure: wait a minute and re-run
(does not count against the 6). Other agents use docker concurrently: touch only this
task's image, work/ and runs/ dirs; do not prune or remove images.
Be honest: REFUTED is as valuable as CANDIDATE. Final message: outcome and 3 lines of why.

Sandbox note (Java): if the gold control fails with a PKIX / certificate error because
Maven or Gradle downloads a plugin at test time, the image's JDK does not trust this
sandbox's proxy CA. Tag the untouched image `<repo>:orig-backup`, import
the sandbox proxy CA bundle (`$SBP_CA_BUNDLE` in env.sh) into the JDK cacerts, commit under the original tag with the
original ENTRYPOINT/CMD, leave no temp files, and record this in patcher.json "notes".
Change nothing else in the image.
