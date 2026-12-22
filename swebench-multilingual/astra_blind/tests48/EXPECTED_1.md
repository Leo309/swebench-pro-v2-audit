# Batch 1 (T01 to T12): expectations, written 2026-12-22 13:21 UTC before the first run
"= base" means the output must equal that of the unpatched code, where that code does not crash. Letters match the RES lines of run.sh.

| Item | Expected | Source |
|---|---|---|
| T01 axios-6539 | a, b: a request for //host is refused or sent to the base host, never to that host | issue |
| | c: 15 ordinary URLs = base. d: buildFullPath, which browsers use too, = base | base; the base unit test calls // absolute |
| T02 babel-15445 | a: the issue input gives a map. c: the same for the generator called directly | issue |
| | b: maps with sourcesContent (full, partly null, none) = base | base |
| T03 babel-15649 | a: no property is left with shorthand true and different names (INVALID) | issue |
| | b, d: the same for defaults, assignment, export, nested, parameters, loops; printed code = base | issue, base |
| | c: shadowed names are not touched = base | base |
| T04 babel-16130 | a: both issue snippets run | issue |
| | b: the program gives [[1,2,true],7,"TypeError"] for every set of user names, with and without Reflect, wherever the base with no user names does | base |
| | c: = base | base |
| T05 caddy-5404 | as I1 in issue5_patch_check | |
| T06 caddy-5761 | the issue line lexes to between, <<, >> | issue |
| | wherever the unpatched lexer gives tokens (listed and 60,000 random inputs): = base. A real heredoc and its error messages for bad markers: = base | base tests |
| T07 caddy-6051 | the issue heredoc works with an empty line kept | issue |
| | wherever the unpatched lexer gives tokens: = base; a non-blank line with wrong indentation stays an error | base |
| T08 docusaurus-8927 | a: paths that go on after .md are left alone and not reported | issue |
| | b: every link the unpatched code resolves = base | base |
| | c: directory "file.md assets" and "file.md/": gap if the base fails | issue in spirit |
| T09 docusaurus-9183 | a: JS, PHP as fence name and as config value are highlighted like js, php | issue |
| | b: no language, language prop, default language = base | base |
| | c: a custom language registered as myLang, and every language name Prism itself registers with capitals, is still highlighted = base | base; the docs describe custom languages |
| T10 docusaurus-9897 | a: a CRLF file gives the same result as the LF file | issue |
| | b: LF content = base. c: a preprocessor that returns CRLF: gap if the base fails | base |
| T11 fastlane-19304 | a: calls without include, exclude or both build the command | issue |
| | b: = base | base |
| T12 fluentd-4311 | a: daily, weekly, monthly start the worker and write the log file | issue |
| | b: integers, command line options, no path, invalid value = base | base |
| | c: the value in the parsed config: only noted | |
