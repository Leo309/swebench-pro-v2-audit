Lexer (caddyconfig/caddyfile/lexer.go): `<<` immediately followed by a space/tab is now a plain token, not a heredoc start, so `between << >>` works.
Heredoc detection is also skipped inside quoted/backtick tokens, so `"<<"` and `` `<<EOF` `` are literal text.
Added lexer test cases for both; existing heredoc tests (incl. `<<HERE SAME LINE` error) still pass.
Ambiguity: a bare `<<` directly followed by a newline still yields the existing "heredoc marker" error (likely a forgotten marker), rather than a silent `<<` token.
Only the caddyfile package tests could be run (no network for other packages' modules).
