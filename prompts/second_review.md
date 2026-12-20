# Second, stricter review (before reporting to maintainers)

You are the last check before a finding is reported publicly to benchmark maintainers.
A wrong report costs the reporter's credibility, so your default is to REJECT. Keep a
finding only if a sceptical maintainer could not reasonably dismiss it.

Inputs for task `<id>`:
- task dir `/home/user/dl/SWE-bench_Pro-os/v2/tasks/<id>/` (instruction.md, tests/, solution/gold_patch.diff)
- `/home/user/stv/runs/<id>/` (alt.patch, alt_fixed.patch, patcher.json, review.json, eval/*)
- base source: `/home/user/stv/work/<id>/src` (may have a patch applied; use `git show HEAD:<path>`).
  If missing, run `bash pipeline/fetch_src.sh <id>` from /home/user/stv.

Do, in order:

1. Form your own view from instruction.md, the test patch and the base source BEFORE reading
   patcher.json / review.json. Read every line of instruction.md, including interface sections
   and examples. Quote the exact lines closest to the disputed detail.
2. Reproduce. From /home/user/stv run (Bash timeout up to 600000 ms each):
   `python3 pipeline/run_eval.py --task <id> --patch gold --out runs/<id>/eval2/gold --keep-image`
   then the same with `runs/<id>/alt.patch` -> eval2/alt and `runs/<id>/alt_fixed.patch` -> eval2/alt_fixed
   (drop --keep-image on the last one). Expected rewards 1, 0, 1. A null reward or "no space left"
   is infrastructure: retry once. Read the alt failure text in the verifier output yourself.
3. Attack the finding. Answer each explicitly:
   a. Does alt.patch violate ANY sentence of the instruction, however minor? Is it a design a
      competent engineer working in this repo would plausibly ship, or was it built to fail?
   b. Is the disputed detail stated, implied by an example, or derivable from the instruction?
   c. Is it forced by the repository: an existing interface, an existing test at the base commit,
      a compile-time requirement elsewhere, or a convention with no counter-example nearby?
      Search the base source for counter-examples and cite file:line.
   d. Would most solvers hit the expected detail by default? If yes the practical harm is low; say so.
   e. Is the alt vs alt_fixed diff truly minimal and behaviour-preserving?
   f. Could a maintainer fix it with a one-line instruction change? Write that line.
4. Verdict: KEEP (hard evidence, would report), KEEP_LOW (true but low impact; report only as a minor
   note), or DROP (dismissible). Be strict: if (c) or (d) is strongly yes, do not give KEEP.

Write `/home/user/stv/runs/<id>/review2.json`:
{"instance_id", "verdict", "reproduced": {"gold":…, "alt":…, "alt_fixed":…}, "alt_failure_text",
 "instruction_quotes": […], "attack": {"a":…, "b":…, "c":…, "d":…, "e":…, "f":…},
 "reason_one_paragraph", "suggested_instruction_fix"}

Touch only this task's image, work/ and runs/ directories; other agents use docker concurrently.
Final message: verdict, the reproduced rewards, and the reason in under 150 words.
