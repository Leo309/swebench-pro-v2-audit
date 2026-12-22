# Who is right on the 5 patches Astra calls wrong: tests and expected results

Written 2026-12-22 12:48 UTC, before any of these tests was run. Patches: H01 pytest-10356, H05 django-11820, H23 sphinx-7748, H56 django-12308, H59 rubocop-13431.

What the writer had already seen: the issue, the patch, Astra's two answers (so also its wording of the hidden test), and the reference patch of rubocop-13431. The writer is a Claude model, like the two raters whose labels are at stake. Expected results below use only the issue text and the repository (documentation or behaviour of the unpatched code); the source is named for each.

Each test runs on the unpatched code, the rejected patch and the reference patch.

| Test | Expected | Source |
|---|---|---|
| H01.a issue example: marks on TestDings | foo and bar | issue |
| H01.b one class, no inheritance, mark foo applied twice, both equal | iter_markers gives 2 | unpatched behaviour |
| H01.c one class, mark data applied twice with an argument whose == raises | collected, no error | unpatched behaviour |
| H01.d class A has prio(1), subclass C(A) has prio(2) | get_closest_marker gives 2 | reference.rst, "the marker closest to the function"; written for nodes, so weak for base classes |
| H05.a ordering option__pk | no error | issue |
| H05.b ordering test__pk, test a plain IntegerField | models.E015 | docs/ref/checks.txt; unpatched behaviour |
| H05.c ordering parent__field1__field2, both plain CharFields | models.E015 | docs/ref/checks.txt; the issue does not mention it |
| H23.a docstring opens with foo(x) and foo(x, y) | both signatures in autodoc | issue |
| H23.b same function in an autosummary table | the table still shows the signature (x) or more, not () | unpatched behaviour |
| H23.c one signature foo(x), next line only the word foo, then text | the line foo stays in the body | unpatched behaviour |
| H23.d signatures ending in a backslash | two signatures | domains.rst describes backslash for long signatures; the issue does not mention it |
| H56.a {"foo": "bar"} | {"foo": "bar"} | issue |
| H56.b InvalidJSONInput | shown as is | issue |
| H56.c {("a", "b"): "c"} | a string, no exception | unpatched behaviour |
| H56.d UUID value (decoder returns UUID, no encoder) | a string, no exception | unpatched behaviour |
| H59.a issue examples good and bad | 0 and 1 offense | issue |
| H59.b arguments over two lines, "; end" on the last argument line, blank line, next method | 0 offenses | cop documentation: around method bodies; unpatched behaviour |
| H59.c empty parentheses over several lines with a blank line inside, and a blank line after ")" | only the blank line after ")" is reported | cop documentation; the issue shows only non-empty arguments |

## Reading, fixed now
- A test is a REGRESSION if the unpatched code meets the expectation and the rejected patch does not.
- **Patch wrong (Astra right that it breaks something):** the issue example fails, or at least one regression. By the raters' own definition OVER_STRICT needs a patch that breaks nothing.
- **Claim not borne out (Claude's label stands):** the issue example works and there is no regression. A test that the unpatched code also fails is a gap the patch left, not something it broke; it is reported as such and does not decide.
- Reported separately, because it bears on fairness and not on the rule: whether the reference patch has the same regression, and whether the regression is what the hidden test caught. If the hidden test failed for another reason, the patch is wrong but the rejection did not detect it.
- Every regression is an edge case someone went looking for; how often it matters in practice is not measured.
- Only patches Astra rejected are tested, so this can lower the count of 30 and cannot raise it. The 20 confirmed patches were not searched for defects in this way.
