# The 20 patches Astra agreed with, tested (2026-12-22)

Expectations and reading: EXPECTED.md, hashed in FROZEN before the first run. Outputs: H*/out_*.txt (H16b, H30b, H40b, H45b: reruns after script fixes, below).

The issue example works for 19 patches; for jq-2650 it could not be tested cleanly (below). Regressions in 5 of 20:

| Patch | Regression | Reference has it too? |
|---|---|---|
| H04 django-12406 | b: the documented empty_label of a required RadioSelect field is ignored | yes |
| H06 gin-3820 | d: the text "abc" for a file field gives no error | yes |
| H15 core-11899 | b: green, written after an @supports block, now comes before it | yes |
| H30 pylint-4551 | b, c: str shown for a value that is an int, and for a forward reference to Node | yes |
| H24 phpspreadsheet-3659 | b: a class outside the library implementing Operand no longer loads | no |

None of the five is what the hidden test failed on. H24 is mostly theoretical (an engine-internal interface), but the rule was fixed beforehand and is applied as written. No regression was found in the other 15. fluentd-4030 leaves a gap: with keepalive the closed-stream error remains, as in the unpatched code; the reference fixes it.

## All 25 tested (these 20 and the 5 Astra rejected)

| Count | Patch wrong | All 25 | Multilingual | Verified |
|---|---|---|---|---|
| strict | any regression | 10/25, 40% [23, 59] | 4/12 | 6/13 |
| fair | a regression the reference does not share | 5/25, 20% [9, 39] | 1/12 | 4/13 |

Of the 30 sampled "both Claude raters OVER_STRICT" labels, those that Astra confirms and no test refutes: strict 15/30, 50% [33, 67]; fair 19/30, 63% [46, 78]. The 5 items Astra called INFRA, UNCLEAR or DEFAULT were not tested and count as not confirmed. Only django-12308 was rejected for the thing it broke. Astra found no basis for the failed expectation in 25 of 30, 83% [66, 93].

## What it means for the labels outside the sample

30 of the 78 labelled tasks were drawn at random within each benchmark, one patch each. Letting the other 48 fail at the sampled rate (natural/label_sensitivity.py; middle and 95% range; exploratory, designed after the results):

| | Multilingual strict | Multilingual fair | Verified strict | Verified fair |
|---|---|---|---|---|
| labelled tasks left | 22 of 42 [14, 30] | 28 of 42 [19, 35] | 17 of 36 [11, 23] | 22 of 36 [15, 27] |
| ABA precision | 22% [14, 33] | 31% [19, 39] | 25% [16, 36] | 33% [22, 42] |
| ABA recall | 37% [26, 48] | 38% [29, 46] | 49% [35, 74] | 52% [39, 75] |
| Sonnet 5.6 precision | 32% [20, 45] | 41% [29, 52] | 22% [13, 31] | 28% [18, 35] |
| Sonnet 5.6 recall | 81% [72, 89] | 83% [77, 90] | 81% [63, 100] | 82% [68, 100] |

This assumes that labels fail equally often whether or not an audit flagged the task; the sample is too small to check that. Ranges leave out the sampling error of the Verified tasks. A task with a second labelled patch may survive on that one, which is not counted. The earlier blind defect hunt, by reading, had noted something in 31 of these 48 tasks (29 minor, 2 major) and in 16 of the 30 sampled ones, so the untested tasks do not look cleaner.

## Changes after the freeze, expectations untouched
- H12 run with network, because Go modules were missing from the image.
- H30b, H40b: wrong command-line use in my script. H45b: missing SECRET_KEY. H16b: test c added, because the issue expression already works in the unpatched code; sqrt(4+I) fails there and works with both patches.
- H40 a does not discriminate: my example files give no message at 0 in the unpatched code either.
- H22 and H45: the unpatched code already does what the issue asks, so these patches change nothing.

## jq-2650
The repository in today's image already contains the two grammar rules that the rejected patch adds, so git apply fails and the patch cannot be put on top of it. (My extra run with an older fallback command, patch --batch without --forward, reversed the patch instead: H44/out_rejected_harness.txt. The installed harness uses --forward and does not do that.) The code with the rules, which is the unpatched repository here, runs the issue examples and passes 373 of 373 existing tests, so no defect is counted. Whether the leaderboard run was affected was not checked.
