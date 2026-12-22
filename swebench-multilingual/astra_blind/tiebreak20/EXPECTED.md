# The 20 patches Astra agreed with: tests and expected results

Written 2026-12-22 12:56 UTC, before any of these tests was run. Same method as ../tiebreak: each test runs on the unpatched code, the rejected patch and the reference patch. Sources: issue text and repository only. Known to the writer beforehand: issue, both patches, Astra's answers, the earlier blind defect hunt. The writer is a Claude model.

"= base" means: the output must equal that of the unpatched code, which works there.

| Item | Test and expected result | Source |
|---|---|---|
| H04 django-12406 | a: required foreign key with RadioSelect in a ModelForm has no blank choice | issue |
| | b: ModelChoiceField declared directly, required, RadioSelect, empty_label "Pick one": label still shown | = base; empty_label is a documented option |
| | c: blank=True keeps the blank choice; Select keeps it | = base |
| H06 gin-3820 | a: empty optional file part: no error, nil file | issue |
| | b: the same with binding:"required": error; c: a real upload is bound | = base |
| | d: the text "abc" sent for a file field: error, not silence | = base |
| H07 fluentd-4030 | a: two threads checking the same pending ack at once: handled once, no error logged | issue |
| | b: with keepalive, socket closed while an ack is pending: no error logged | issue says "no error"; keepalive is not mentioned, so a gap if the base also fails |
| H12 caddy-4943 | a: cookie filter on the header array replaces sessionid | issue |
| | b: cookie, query, regexp, ip_mask, hash filters on plain strings; c: cookie filter on an integer array | = base |
| H15 core-11899 | a: declarations inside @media get the scoped selector | issue |
| | b: "@media { @supports {color: blue} color: green }" beside a nested rule keeps green after blue | = base; CSS order |
| | c: a rule without nested rules | = base |
| H16 sympy-17318 | a: the issue expression comes back without an error | issue |
| | b: sqrtdenest, radsimp and split_surds on 12 other expressions | = base |
| H21 carbon-3041 | a: string dates then a time zone object: first day in Melbourne | issue |
| | b: dates only; zone first; date objects plus zone; dates with their own offset; interval and count | = base |
| H22 redis-11734 | a: BITCOUNT missing 0 gives a syntax error | issue |
| | b: 14 other BITCOUNT calls | = base |
| H24 phpspreadsheet-3659 | a: nested IF with structured references is calculated | issue |
| | b: a class outside the library that implements the public interface Operand still loads | = base |
| H25 three.js-25687 | a: up (1,0,0) survives the round trip | issue |
| | b: default object: JSON and round trip; c: the same with DEFAULT_UP (0,0,1) | = base for the restored up |
| H30 pylint-4551 | a: the issue class shows str for a | issue |
| | b: a: str, reassigned to int before self.a = a: no str shown | = base; that is the value's type |
| | c: string forward reference to class Node: no str shown | = base; the annotation is not str |
| | d: Optional, List and Union annotations: no crash | = base |
| H31 fastlane-20642 | a: "iPhone 13 Pro" file name gives the 13 Pro | issue |
| | b: every device and resolution, by name and by id: whatever the base detects correctly stays correct; c: names without a device | = base |
| H33 django-16667 | a: huge year, month or day: form invalid, no crash | issue |
| | b: 1,000 other combinations of year, month and day | = base |
| H40 pylint-4970 | a: 0 gives no duplicate-code message | issue |
| | b: 4 and 2 report as before; c: the symilar command with 4 | = base |
| H43 redis-11279 | a: a reset user lists like a new one | issue |
| | b: skip-sanitize-payload then reset lists like a new one; c: explicit flags are still listed | issue; = base |
| H44 jq-2650 | a: the issue's expressions work | issue |
| | b: the repository's jq.test suite without new cases; c: 20 other expressions | = base |
| H45 django-13513 | a: raise from None shows only the new error | issue |
| | b: explicit cause, implicit context, both | = base |
| H52 astropy-13033 | a: message names flux as missing | issue ("informs the users required columns are missing") |
| | b: one required column, wrong first column | = base |
| H54 sympy-20916 | a: omega0 prints with a subscript | issue |
| | b: pretty and latex of 14 ASCII names | = base |
| H58 sympy-18199 | a: nthroot_mod(17*17, 5, 17) gives 0 | issue |
| | b: all primes to 31, exponents 1 to 8, a from 0 to 2p: every answer the base gets right stays right, checked by brute force | = base |

## Reading, fixed now
- Regression, patch wrong and gap: as in ../tiebreak/EXPECTED.md.
- Two counts are given for all 25 (these 20 and the 5 before): **strict** = any regression; **fair** = at least one regression that the reference patch does not share. "Fair" is needed because a flaw the project itself merged cannot show that a patch is below its standard. By that count the first 5 give 4 (rubocop-13431 drops out); this is known when writing this.
- If the issue example fails, the patch is wrong in both counts.
- Every label not shown wrong here is only "not refuted": the search was finite, by one model.
