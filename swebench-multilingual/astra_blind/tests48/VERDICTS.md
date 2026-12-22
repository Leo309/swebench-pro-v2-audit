# Working verdicts
T01 none | T02 none | T03 none | T04 none | T05 none | T06 none (reference: panics on "<<\n") | T07 none
T08 own: link to file.md left unresolved when the same line holds a longer path file.md__s/ (reference correct)
T09 shared: custom Prism language registered as myLang no longer highlighted (reference the same)
T10 none | T11 none
T12 none. The issue error does not occur in the image on any variant (logger 1.7.0 accepts symbols), so run2.sh (written after run 1) checks the value passed to Logger: base :daily, rejected and reference "daily".
T13 none (two compiler warnings per build with -Wall -Wextra that the base lacks: not counted)
T16 none | T20 none
T18 own: two generated pages (or a generated page and a source file) with the same file name no longer reported as a conflict; also ArgumentError for a path below a directory named ~x. Reference correct.
T19 shared: "foo (= 1), bar (= 2)" in one flag, which builds a valid package today, is refused. The reference refuses it too and also refuses libstdc++6, libfoo.so.1, foo:any.
T14 none (reference: no panic but the parameters are empty) | T15 none (reference does not fix the issue example, known)
T17 none | T25 none (33 of 3,185 calls change, all with start beyond end, all to "")
T26 none (~x&.bar inside a hash: base gives invalid code, patch rewrites it again and again; both wrong)
T21 none
T22 shared: after the WAL directory is removed or emptied, the last snapshot (idx 1) is ahead of the new WAL (segment 0), so it is skipped and its 20,000 samples are gone; the base loads them. The reference does the same.
T24 shared (weak): a metric named atan2 can no longer be written by its bare name; {__name__="atan2"} still works. The reference does the same.
T28 none (48 generated expressions like km/s/Mpc-1.A now give an error; the base gave a value the issue calls wrong) | T29 none (reference drops 2,252 of the generated strings the base parses)
T30 own (weak): a path converter whose to_python returns None is no longer translated. Reference correct here, but it drops None from the view arguments.
T27 none. The zsh completion becomes '*::paths:_files' as in mv; every command line = base. (Reference replaces the message of a bare `cp` and `cp -t d` by clap's; same exit code.) run2: only the grep for the completion line.
T31 none. All reassigned queries right, also values_list; 812 existing tests pass. (Reference turns a flat values_list assigned to a query of the same shape, right on the base, into dicts.) run2: exception in one print line caught, one missing test label removed.
T32 none.
T33 own, weak. Foreign key to a column of a table without primary key: the generated model gets to_field='a', and the system check now stops with fields.E311; base and reference generate no to_field there. The model of the other table is unusable in all three (no id column). (Reference writes to_field='class' for a renamed column, generated models do not load.) run2 pending: SQL text of the first case.
T34 none.
T38 none (also right for AnnotationBbox, which the reference leaves).
T40 own, weak. reset_index(['z','a'], drop=True) on a three-level index: z, a coordinate on the base, becomes a data variable. (base reports a wrong len there; reference drops z.)
T41 none. (Reference could not run in the image: appdirs is not installed.)
T42 own, weak. 'foo,,bar' gives an empty pattern: with bad-names-rgxs every name is flagged, with ignore-patterns no file is linted at all. Reference right for ',,' but has the same fault for ', ,' and for a trailing comma.
T44 own, weak. dirhtml+svg, nested pages: one link that the base gets right (../aa#pkg.A) is broken; all links of the html builder (the issue) are right. (Reference leaves nested pages of the html builder broken: 6 of 9 links.) run2: attribute prefix in the regular expression.
T46 none (parentheses exactly around sums; the reference puts them round everything, also a doubled pair for Lambda).
T39 none.
T23 none. (rejected = reference in all ten cases.)
T43 none.
T48 shared. Mod(x, 1/sqrt(y)) and the like: printed as x % 1/sqrt(y), a silently wrong value; right on the base. The reference does exactly the same (and leaves -3*Mod(x, y)/2, in the scope of the issue, wrong).
T45 none. (One existing test expects the old exp_polar form; fails with the reference as well, and test.patch changes it.)
T35 shared, weak. rc_context({"backend": "svg"}) no longer puts the earlier backend back at the end when that was the automatic one; the reference does the same on purpose.
T47 none. Only braces added. (A tensor squared keeps its double superscript, gap; the reference fixes it.) Four existing tests that spell out the old text fail, five with the reference.
T36 shared, weak. For a boolean array an explicit locator= is now ignored, the base followed it; the reference does the same. (c line, counted because the base did better.)
T37 none. (Passing the colormap object under another name still fails, gap; the reference fixes it.)
