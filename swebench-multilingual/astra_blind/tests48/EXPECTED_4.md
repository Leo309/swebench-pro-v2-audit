# Batch 4 (T39 to T48): expectations, written 2026-12-22 before the first run of this batch
"= base", and lines marked c, as in EXPECTED_2.md and EXPECTED_3.md.

| Item | Expected | Source |
|---|---|---|
| T39 xarray-6938 | a: the original is unchanged by swap_dims | issue |
| | b: result = base; original unchanged | base |
| T40 xarray-6992 | a: the result has a repr and a length; dropped names are no longer coordinates | issue |
| | b: = base wherever the base gives a consistent dataset; a remaining coordinate must not turn into a data variable | base |
| T41 pylint-4661 | a: with XDG_DATA_HOME set the data goes there; without it, no .pylint.d in the home directory | issue |
| | b: PYLINTHOME is obeyed, a second run remembers the first, broken home directories do not crash = base. c: noted | base |
| T42 pylint-8898 | a: commas inside {} do not split | issue |
| | b: every other list = base. b2: empty entries are dropped and match nothing = base. c: noted | base |
| T43 pytest-5840 | a (simulated on Linux with normcase replaced by lower()): the package imports | issue |
| | b: paths, symlinks, conftest loading = base | base |
| T44 sphinx-10614 | a: every link in the SVG of an inheritance diagram opens an existing page and anchor, from pages at every depth | issue |
| | a, b: every link that works on the base still works, for html and dirhtml, svg and png, and for plain graphviz links | base |
| T45 sympy-13852 | a: the two results named in the issue | issue |
| | b: every value that is numerically right on the base stays right; sums, integrals and hyperexpand give equal results (another form is fine) | base |
| T46 sympy-18763 | a: the sum is in parentheses | issue |
| | b: = base (or with added parentheses). c: noted; no crash where the base has none | base |
| T47 sympy-21930 | a: no double superscript | issue |
| | b: = base apart from the added braces; balanced braces; no new double script. c: gap | base |
| T48 sympy-22080 | a: the lambdified value is right with every module | issue |
| | b, b2, b3, b4: every value that is right on the base stays right; the other printers = base | base |
