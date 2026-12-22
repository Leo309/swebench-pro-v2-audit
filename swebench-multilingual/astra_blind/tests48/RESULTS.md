# The other 48 labelled tasks, tested (2026-12-22)

One patch per task, drawn with seed 20261222 (sel.json). Expectations: EXPECTED_1 to 4.md, each hashed in FROZEN_1 to 4 before the first run of its batch. Outputs: T*/out*_{base,rejected,ref}.txt. Verdict per task: VERDICTS.md. Data: paper_data/tests48.json, natural/actual_labels.py and .txt.

34 patches show no regression. 14 of 48 (29%) break something the unpatched code does; in 7 the reference patch breaks the same thing.

| Patch | What it breaks | Reference too? | Weak |
|---|---|---|---|
| T08 docusaurus-8927 | link `file.md` stays unresolved when the same line holds a longer path that contains it | no | yes |
| T09 docusaurus-9183 | a custom Prism language registered as `myLang` is no longer highlighted | yes |  |
| T18 jekyll-9141 | two generated pages, or a generated page and a source file, with the same file name are no longer reported as a conflict; ArgumentError for a path below a directory named `~x` | no |  |
| T19 fpm-1829 | `foo (= 1), bar (= 2)` in one flag is refused | yes |  |
| T22 prometheus-11859 | after the WAL directory is emptied, the 20,000 samples of the last snapshot are not loaded | yes |  |
| T24 prometheus-9248 | a metric named `atan2` can no longer be written by its bare name | yes | yes |
| T30 django-11477 | a path converter whose `to_python` returns None is no longer translated | no | yes |
| T33 django-15037 | foreign key to a table without primary key: generated model stops with fields.E311 | no | yes |
| T35 matplotlib-23299 | `rc_context({"backend": ...})` does not put the automatically chosen backend back | yes | yes |
| T36 matplotlib-24870 | an explicit `locator=` is ignored for boolean arrays | yes | yes |
| T40 xarray-6992 | `reset_index(["z","a"], drop=True)` on a three-level index turns the coordinate z into a data variable | no | yes |
| T42 pylint-8898 | `foo,,bar` gives an empty pattern that matches every name, or ignores every file | no | yes |
| T44 sphinx-10614 | dirhtml with svg, nested pages: one link that works today is broken | no | yes |
| T48 sympy-22080 | `Mod(x, 1/sqrt(y))` is printed as `x % 1/sqrt(y)`, a silently wrong value | yes |  |

"Weak" is my mark, set after the results: unusual input, or a change the project made on purpose. 9 of the 14 are weak.

## All 73 tested (25 before, 48 now; 5 of the 78 not tested)

| Count | Patch wrong | All | Multilingual | Verified |
|---|---|---|---|---|
| strict | any regression | 24/73, 33% [23, 44] | 10/39 | 14/34 |
| fair | a regression the reference does not share | 12/73, 16% [10, 27] | 3/39 | 9/34 |

The 48 fail less often than the 25 (14/48 against 10/25 strict, not a clear difference, p = 0.43), so the extrapolation in tiebreak20 was too gloomy. It also counted the 5 sampled items Astra called INFRA, UNCLEAR or DEFAULT as wrong; they were never tested. Here they are counted once as wrong and once as right, which gives the ranges below.

| | Multilingual strict | Multilingual fair | Verified strict | Verified fair |
|---|---|---|---|---|
| labels left | 29-32 of 42 | 36-39 of 42 | 20-22 of 36 | 25-27 of 36 |
| ABA precision | 31-36% | 36-42% | 29-33% | 38-42% |
| ABA recall | 38-41% | 36-38% | 45-48% | 52-54% |
| Sonnet 5.6 precision | 43-48% | 54-59% | 29-31% | 33-35% |
| Sonnet 5.6 recall | 83-84% | 83-85% | 83-84% | 85-86% |

The ranges show only the 5 untested tasks, not sampling error. On Multilingual Sonnet 5.6 finds more of the remaining tasks than ABA in all four variants (exact McNemar p at most 0.001). Labels fail about as often on tasks ABA flagged (16/43 strict, 9/43 fair) as on the others (8/30, 3/30).

Execution-supported tasks: 32 of the 37 carry a both-rater label, 30 of those were tested, 9 patches (strict) or 3 (fair) break something. "Execution-supported" therefore does not mean that the rejected patch is free of faults.

## Limits
- Labels, expectations, scripts and verdicts are the work of Claude models. The writer had read the patches, the references and the earlier defect hunt. No person checked them, and Astra has not rated these 48.
- No regression found is not proof that there is none. One patch per task; docusaurus-8927, jekyll-9141, django-11477 and pylint-8898 have a second labelled patch that was not tested.
- A faulty patch does not make the hidden test fair. Whether the hidden test caught each fault was not examined for these 48.
- Reference patches have faults of their own that the rejected patch does not share, for example T06, T14, T15, T28, T29, T31, T33, T44 (VERDICTS.md). Not counted here.
- Behaviour only noted (lines marked c) counts when the unpatched code did better; T36 rests on that rule.

## Changes after the freeze, expectations untouched
- Script faults: T02 (regular expression), T06, T07 (unused import), T11 (scope), T27 (only the wrong lines were printed), T31 (uncaught error in one print line, one test label), T33 (SQL of the first case did not reproduce the issue), T40 (a test file that does not exist), T44 (attribute prefix; the first run saw no svg link at all).
- T12: a check of the value passed to Logger was added, because the issue's error does not occur with the logger version in the image.
- T14, T15, T17, T22, T24: `go test` without -v had hidden the output. T24 run3: the metric is added through the appender.
- T23 needs network for Go modules. One run failed because the disk was full and was repeated.
- T35 to T37, T39, T40: first download failed for lack of disk space, no run had started.
- T41: the reference could not run, its dependency appdirs is not in the image.
