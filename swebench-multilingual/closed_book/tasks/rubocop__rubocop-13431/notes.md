Layout/EmptyLinesAroundMethodBody: the body-beginning check now starts after the last line of the argument list (not the `def` line), so a blank line after multi-line arguments is flagged and autocorrected.
Endless methods: the start line is the `=` line; if the body begins on that line the cop returns early, otherwise the new start line would flag the blank line *after* `def f(\n a\n) = x` (a false positive I hit while testing).
Added specs (parenthesized, class method, unparenthesized args, endless) and a doc example. Layout specs: 4037 pass.
No changelog entry added: the issue text gives no issue/PR number or author handle, and I did not want to invent them.
Ambiguity: the issue shows only the body beginning; the body-end check was already independent of the arguments and is unchanged.
