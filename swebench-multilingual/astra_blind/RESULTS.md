# Astra 6.3 blind labels, 60 patches (2026-12-22)

Scored with collect.py; reading fixed beforehand in RULE.md. Numbers recompute with ../paper_data/recompute.py. All raters are models; no human has checked these patches.

| Stratum (two Claude raters) | Astra also says OVER_STRICT |
|---|---|
| P, both OVER_STRICT | 20/30, 67% [49, 81] (Multilingual 11/15, Verified 9/15) |
| X, raters differ | 2/8 |
| D, both DEFAULT | 2/8 |
| L, both LEGIT | 0/14 |

Too strict against the rest: Astra and rater A (Opus 5.6) 75%, kappa 0.52; Astra and rater B (Sonnet 5.6) 75%, kappa 0.50. The sample is half P, so these are not values for all tasks.

**Reading by the rule: 60% to 80%, so majority-of-three numbers are the main ones.** The rule has a flaw found only after the labels were seen: P already has two votes, so a majority of three can never overturn a P item. Its vote matters only on patches where exactly one Claude rater said OVER_STRICT (36, of which it rated 6); leaving the other 30 open gives a range, computed in recompute.py. The 67% is shown beside these numbers.

Tests of the 5 LEGIT calls: tiebreak/RESULTS.md (Astra right on all five that the patch breaks something).

The 10 P items not confirmed: LEGIT 5 (pytest-10356, django-11820, sphinx-7748, django-12308, rubocop-13431), INFRA 2 (prometheus-10633, pylint-4604), UNCLEAR 2 (fluentd-3641, rubocop-13393), DEFAULT 1 (django-16642). In 25 of 30 P items Astra found no basis for the failed expectation in the issue or repository; in 5 of those it still did not choose OVER_STRICT. Breakdown chosen after seeing the labels.

Items 1-17 against 18-60 (separated by a usage limit): P confirmed 6/9 and 14/21; agreement with rater A 13/17 and 32/43. No visible difference, but the first part is small.

Limits, as reported by the Mac run (RUN_INFO.md, logs not seen here): network off, read-only; 19 commands refused by the sandbox, all attempts to run code, so Astra judged by reading only. H56 (django-12308) marked as remembered. H17's step 2 prompt was sent twice in one thread; H18 and H19 were restarted from scratch.
