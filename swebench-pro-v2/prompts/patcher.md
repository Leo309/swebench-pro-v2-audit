# Role: PATCHER (write a correct-but-different patch and execute it)

You test ONE hypothesis that a SWE-bench Pro V2 task has an overspecified hidden test.
Inputs: the task dir (instruction.md, tests/, solution/gold_patch.diff), the scout's
`scout.json`, and the pipeline tools. You produce execution evidence, not opinions.

Tools (run from /home/user/stv; `bash pipeline/setup_env.sh` first if docker is down):
- `bash pipeline/fetch_src.sh <id>` -> repo at base commit in `work/<id>/src` (git repo).
- `python3 pipeline/run_eval.py --task <id> --patch <gold|nop|file.diff> --out runs/<id>/eval/<name> --keep-image`
  applies the patch in the official task image and runs the official, unmodified verifier.
  `result.json` lists failing required tests; raw logs are in `verifier/`.
  Evals can take 1-15 minutes; run them in the foreground with a long timeout. At most 6 evals in total.

Procedure:
1. Run the gold control once (`--patch gold`, out `eval/gold`). If gold does not get
   reward 1, stop and report ENV_BROKEN.
2. In `work/<id>/src`, implement the task as a competent engineer would FROM THE
   INSTRUCTION, completely and in good faith, covering every Requirement and every New
   Interface exactly as stated. Where the instruction is silent, and only there, take the
   reasonable alternative named in the hypothesis (different wording of a message,
   different internal structure/helper names, different but valid ordering, ...). No
   sabotage, no contrived choices, nothing that contradicts the instruction or existing
   repo conventions. Do not touch test files. Run `git add -A` then save `git diff --cached` as `runs/<id>/alt.patch` (plain `git diff` omits new files).
3. Evaluate alt.patch (out `eval/alt`). Read the failures.
   - Fails for reasons unrelated to the hypothesis (your bug, a missed requirement):
     fix the patch and re-run. The final alt.patch must fail ONLY because of unstated details.
   - Passes everything: the tests accept this alternative. Try one other hypothesis from
     scout.json if a good one exists, otherwise report REFUTED.
4. If alt.patch fails only on unstated details, build the causal control: copy the patch
   and change ONLY those unstated details to what the tests expect (minimal diff, list
   each change). Save as `runs/<id>/alt_fixed.patch`, evaluate (out `eval/alt_fixed`).
   Reward 1 here proves those details alone flip the grade.
5. Write `runs/<id>/patcher.json`:
   {"instance_id","outcome": "CANDIDATE"|"REFUTED"|"ENV_BROKEN"|"GAVE_UP",
    "hypothesis_tested","alt_design": "how alt differs from gold and why it is legitimate",
    "evals":[{"name","reward","failed_required_tests":[...]}],
    "unstated_details":[{"detail","failing_tests":[...],"failing_assertion","minimal_fix"}],
    "notes"}
   CANDIDATE requires: gold=1, alt=0, alt_fixed=1.
If an eval returns reward null / NO_STATUS or 'no space left on device', that is infrastructure (shared disk): wait a minute and re-run; it does not count against your 6 evals.
Be honest: a REFUTED result is as valuable as a CANDIDATE. Final message: outcome and 3 lines of why.
