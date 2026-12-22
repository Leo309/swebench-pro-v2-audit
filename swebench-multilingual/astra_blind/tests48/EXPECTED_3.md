# Batch 3 (T28 to T38): expectations, written 2026-12-22 before the first run of this batch
"= base", and lines marked c, as in EXPECTED_2.md. A changed error type for input that fails on the unpatched code too is not counted. The existing test files named at the end of each run.sh should pass as on the base.

| Item | Expected | Source |
|---|---|---|
| T28 astropy-14369 | a: every division applies to the unit that follows it; the table of the issue has J / (m s kpc2) and J / (s kpc2) | issue |
| | e: every generated expression that the base reads left to right is still read that way. b: = base where the base is right, and still an error where the base gives one or something correct | base |
| T29 django-10999 | a: a value is returned for hours with negative minutes or seconds | issue (its own regular expression) |
| | b: every string the base parses gives the same value | base |
| T30 django-11477 | a: missing optional named groups are translated | issue |
| | b: every URL the base translates gives the same result; resolve() gives the same args and kwargs = base | base |
| T31 django-13406 | a: the reassigned values() and annotate query gives dicts equal to the direct result | issue |
| | a2: the same for values_list: hoped for (gap) | issue in spirit |
| | b: = base | base |
| T32 django-14534 | a: id_for_label equals the id in the rendered input | issue |
| | b: = base. c: noted | base |
| T33 django-15037 | a, a2: to_field names the referenced field; the generated models load | issue |
| | b: = base, in particular no crash where the base has none | base |
| T34 django-15695 | a: forwards, backwards and forwards again without a crash; the new name is there at the end | issue |
| | b: index names and statements = base (a skipped statement is fine only if the name does not change) | base |
| T35 matplotlib-23299 | a: figures stay open, get_backend names the loaded backend | issue |
| | b: = base, with and without MPLBACKEND | base |
| T36 matplotlib-24870 | a: levels [0.5] for contour; contourf also draws a sensible two-region picture | issue |
| | b: = base, levels and image | base |
| T37 matplotlib-25479 | a: set_cmap with the registered name, then imshow works | issue |
| | b: = base | base |
| T38 matplotlib-26466 | a: the picture after changing the array equals the one without the change; a2 the same for AnnotationBbox (gap) | issue |
| | b: = base wherever the base draws | base |
