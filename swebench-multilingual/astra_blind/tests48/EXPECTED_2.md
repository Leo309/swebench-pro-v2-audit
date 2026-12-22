# Batch 2 (T13 to T27): expectations, written 2026-12-22 13:36 UTC before the first run
"= base" means the output must equal that of the unpatched code, where that code does not crash or show the issue's bug. Letters match the RES lines of run.sh. Lines marked c are gaps or observations: a failure there counts as a regression only if the unpatched code did better.

| Item | Expected | Source |
|---|---|---|
| T13 fmt-3863 | a: {:s} prints the characters, {:?s} the escaped quoted string. b, b2: every format that works today = base. d: the same as a for list, array, deque, set, empty | issue, base |
| | c, c2: s on a range of non-characters stays an error; combinations with n: noted | base |
| T14 gin-2755 | a: HandleContext on a fresh test context serves routes with one, several and catch-all parameters, no panic | issue |
| | b: ordinary requests with all four settings, forwarding, Copy, 400 concurrent requests = base; the package tests pass | base |
| T15 gin-3227 | RedirectTrailingSlash=false, RedirectFixedPath=true: /ping/ gives 404 and /dir gives 404 | issue |
| | the other three settings = base in every line; under the issue's setting, paths that differ in more than the slash (/PING, //ping, /../ping, /path4 to /Path4/) are redirected = base (existing test) | base |
| T16 gson-2479 | a: IllegalArgumentException for Object, JsonElement and subclasses, and for the hierarchy call with JsonElement and subclasses | issue |
| | b: every other registration, result and error message = base, including the hierarchy call with Object, factories and @JsonAdapter | issue, base |
| T17 terraform-34900 | a: second plan with the same configuration is NoOp, third with a changed value is Update, for sets and sets inside lists | issue |
| | b: list, map, single, plain sets, attributes = base; an output that exposes a set with a sensitive part still needs sensitive = true | base |
| T18 jekyll-9141 | a: one file read twice gives no conflict | issue |
| | b: real conflicts are still reported = base. b2, b3: two different generated pages with the same file name are still reported = base. b4: no crash = base | base |
| T19 fpm-1829 | a: every operator other than = is refused | issue |
| | b, b2: values that build today and that dpkg-deb builds without a warning = base | base, Debian policy (Provides takes a comma-separated list) |
| | c: malformed values: noted | |
| T20 php-cs-fixer-7998 | a: the name of a typed constant is kept | issue |
| | b: = base, both settings. c: noted | base |
| T21 lombok-3215 | a: compiles and runs, javac and ecj | issue |
| | b: = base, including the generated signatures and delombok output of all SuperBuilder test files | base |
| T22 prometheus-11859 | a: the newer snapshot is used, no samples are lost after any restart | issue |
| | b: repeated restarts keep all samples. b2: after the WAL was removed, emptied or cut to its last segment, the samples from the snapshot are still there = base. b3: = base | base |
| T23 prometheus-14861 | a: agent stops with rc 0 and no panic on INT and TERM | issue |
| | b: server mode = base. c: agent with bad web config or port in use: no panic hoped for | base |
| T24 prometheus-9248 | a: atan2 works between scalars, and between vectors as before | issue |
| | b: = base. b2: a metric named atan2 can still be queried = base if the base allows it. c: noted | base |
| T25 redis-12272 | GETRANGE and SUBSTR 0 -500 give "". Every pair whose resolved start is at most its resolved end = base; other pairs give "" | issue, base |
| T26 rubocop-13687 | a: the corrected keyword-argument code is valid Ruby and calls the operator with safe navigation on the same arguments | issue |
| | b: where the base gives valid code, the patch gives valid code with the same meaning (same syntax tree). c: gap | base |
| T27 coreutils-6690 | a: the zsh completion of cp completes files for every operand, like mv | issue |
| | b: = base for every command line, text and exit code. c: noted | base |
