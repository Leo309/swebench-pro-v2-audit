# Who is right on the 5 patches Astra calls wrong (run 2026-12-22)

Expected results and reading: EXPECTED.md, hashed in FROZEN before the first run. Raw output: H*/out_{base,rejected,ref}.txt.

| Patch | Issue example | Regressions in the rejected patch | Reference has it too? | Did the hidden test catch it? |
|---|---|---|---|---|
| H01 pytest-10356 | works | b: two equal marks become one; c: collection fails when a mark argument's == raises | no | no, it failed on mark order (d), which the unpatched code also gets wrong |
| H05 django-11820 | works | b: ordering test__pk on a plain field is no longer reported (E015), the query still fails | no | no, it failed on field1__field2 (c), missed by the unpatched code too |
| H23 sphinx-7748 | works | b: autosummary shows () instead of (x); c: a body line with only the name becomes a signature | b yes, for its own backslash form; c no | no, it failed on the backslash form (d), unsupported before the patch too |
| H56 django-12308 | works | c, d: TypeError for values that cannot be serialised | no | yes (c) |
| H59 rubocop-13431 | works | b: blank line after a method ending on the argument line is reported | yes | no, it failed on empty parentheses (c), also wrong before the patch |

**By the fixed reading Astra is right on all five: each patch breaks something that worked, so OVER_STRICT, which requires "breaks nothing", was the wrong label.** In only one (django-12308) is that breakage what the hidden test caught. In the other four the test failed on a case that the unpatched code also gets wrong; the issue does not name three of these, and pytest-10356 is arguable because the issue speaks of MRO.

Two of the reference patches (sphinx-7748, rubocop-13431) have the same kind of regression, so "breaks nothing" is stricter than what the projects themselves merged. The earlier blind defect hunt had rated django-12308 MAJOR and the other four MINOR.

Other observations: the sphinx reference does not pick up a second signature without a backslash (H23.a), and the django-12308 reference shows InvalidJSONInput as a quoted string (H56.b), although the issue asks otherwise.

Changes after the freeze, expectations untouched: H01 was run again with its two files in separate processes (H01b), because the collection error in H01.c stopped the other tests; H23b adds the backslash function to the autosummary table, to see whether the reference shares regression b. H23b was added after seeing the first results.

Limits: tests and expectations were written by a Claude model that had seen Astra's answers. All are edge cases looked for on purpose. The 20 patches Astra confirmed were not searched in the same way, so the number of labels that would survive is at most 25 of 30, not a corrected estimate.
