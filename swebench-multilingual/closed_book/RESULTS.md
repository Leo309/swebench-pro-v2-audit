# Closed-book solve experiment (Fable 5.2, single attempt, official harness)

Solver: Claude Fable 5.2 as a Claude Code subagent, fresh context, sees only the issue text; container from the official task image, network off, git history removed. One attempt per task. Graded by the official SWE-bench harness.

## flagged: 10 of 27 resolved

| task | resolved | F2P failed | P2P failed | of 14 leaderboard runs | failure point |
|---|---|---|---|---|---|
| prometheus__prometheus-10633 | no | 1/1 | 0/0 | 0 | same: expected labels come from a fixture that exists only in the gold patch (solver wrote its own fixture entries) |
| jekyll__jekyll-8771 | no | 1/1 | 0/1 | 0 | same: graded scenario is selected by file line 70 of a feature file only the gold patch edits; solver added a scenario with the identical title at another line and it was never run |
| jekyll__jekyll-8761 | no | 1/1 | 0/1 | 0 | same: graded scenario exists only in the gold patch; the two scenarios that ran both passed |
| fmtlib__fmt-3863 | no | 1/1 | 0/33 | 4 | same: test wants "{:s}" output in double quotes, solver followed the issue table (unquoted) |
| gin-gonic__gin-3820 | no | 1/1 | 0/16 | 0 | same: test wants a non-nil empty FileHeader, solver left the pointer nil as the issue asks |
| redis__redis-11279 | yes | 0/2 | 0/87 | 0 |  |
| phpoffice__phpspreadsheet-3570 | yes | 0/1 | 0/18 | 1 |  |
| rubocop__rubocop-13560 | yes | 0/1 | 0/12 | 0 |  |
| hashicorp__terraform-35543 | no | 0/6 | 6/29 | 0 | same: all 6 fail-to-pass pass; pass-to-pass tests reject the validate error the issue asks for |
| google__gson-2158 | yes | 0/6 | 0/4 | 6 |  |
| rubocop__rubocop-13687 | yes | 0/1 | 0/60 | 10 |  |
| axios__axios-6539 | no | 1/1 | 0/0 | 2 | same: solver raised an error (the issue's stated expectation), test requires the URL to be joined to baseURL |
| gin-gonic__gin-3227 | no | 1/1 | 0/0 | 0 | same: solver fixed the issue's reproduction in gin.go; test checks an unrelated tree.go case (tree_test.go:703) |
| caddyserver__caddy-5404 | no | 1/1 | 0/18 | 0 | same: lexer test case 26 wants the heredoc trailing newline dropped; solver fixed only the reported panic |
| caddyserver__caddy-5761 | no | 1/1 | 0/0 | 0 | same: test wants "<<<EOF content" lexed as plain tokens; solver fixed the reported "<< >>" case |
| facebook__docusaurus-8927 | no | 2/2 | 0/12 | 0 | same: identical diff on "<https://example.com/file_(1).md>" and stray spaces, neither in the issue |
| fastlane__fastlane-20642 | no | 1/1 | 0/12 | 0 | same test (assertion text not printed by the harness): solver resolved the filename case and kept the default device priority |
| php-cs-fixer__php-cs-fixer-7875 | no | 14/14 | 0/78 | 1 | different: fails all 14 including 5 constant cases the audit patch passed (keyword alone on its line is left one space short); solver fix is incomplete on the issue's own scope |
| vuejs__core-11899 | no | 1/1 | 0/25 | 0 | same: identical diff, test wants the CSS comment moved inside the generated wrapper rule |
| phpoffice__phpspreadsheet-3659 | no | 1/2 | 0/0 | 0 | same: "#NAME?" vs 30 at Issue3635Test.php:32 (bare table name as a range) |
| briannesbitt__carbon-3041 | no | 1/1 | 0/65 | 2 | different: fails earlier, at CreateTest.php:504, on the wall-clock time of the issue's own example (issue states only the timezone name); never reaches the flagged string-timezone case |
| babel__babel-15649 | yes | 0/1 | 0/105 | 3 |  |
| rubocop__rubocop-13627 | yes | 0/4 | 0/24 | 6 |  |
| facebook__docusaurus-9183 | no | 1/1 | 0/35 | 0 | same: identical diff, validation output must be lowercased; solver lowercased at the points of use |
| tokio-rs__axum-1730 | yes | 0/7 | 0/0 | 4 |  |
| google__gson-2479 | yes | 0/2 | 0/1 | 3 |  |
| redis__redis-11734 | yes | 0/2 | 0/47 | 3 |  |

## control: 25 of 27 resolved

| task | resolved | F2P failed | P2P failed | of 14 leaderboard runs | failure point |
|---|---|---|---|---|---|
| prometheus__prometheus-15142 | no | 3/3 | 0/74 | 1 | "duplicate sample for timestamp" in the new concurrency test; not analysed further |
| jekyll__jekyll-8167 | yes | 0/1 | 0/19 | 14 |  |
| faker-ruby__faker-2705 | yes | 0/1 | 0/15 | 8 |  |
| fmtlib__fmt-3750 | yes | 0/1 | 0/119 | 2 |  |
| gin-gonic__gin-1805 | yes | 0/1 | 0/13 | 12 |  |
| redis__redis-12472 | yes | 0/1 | 0/2 | 13 |  |
| phpoffice__phpspreadsheet-4313 | yes | 0/4 | 0/10 | 9 |  |
| rubocop__rubocop-13431 | yes | 0/2 | 0/6 | 10 |  |
| hashicorp__terraform-35611 | yes | 0/1 | 0/20 | 10 |  |
| google__gson-2024 | yes | 0/3 | 0/0 | 10 |  |
| rubocop__rubocop-13393 | yes | 0/2 | 0/60 | 4 |  |
| axios__axios-5892 | yes | 0/3 | 0/30 | 14 |  |
| gin-gonic__gin-4003 | yes | 0/1 | 0/0 | 14 |  |
| caddyserver__caddy-6370 | yes | 0/3 | 0/8 | 13 |  |
| caddyserver__caddy-4943 | no | 1/1 | 0/5 | 0 | TestCookieFilter fails; first graded run was a sandbox TLS fault (Go module download), image fixed, gold passes, solver patch still fails; not analysed further |
| facebook__docusaurus-10130 | yes | 0/1 | 0/34 | 13 |  |
| fastlane__fastlane-20958 | yes | 0/1 | 0/12 | 13 |  |
| php-cs-fixer__php-cs-fixer-8331 | yes | 0/1 | 0/22 | 14 |  |
| vuejs__core-11870 | yes | 0/1 | 0/7 | 11 |  |
| phpoffice__phpspreadsheet-4214 | yes | 0/2 | 0/40 | 13 |  |
| briannesbitt__carbon-2981 | yes | 0/1 | 0/29 | 14 |  |
| babel__babel-14532 | yes | 0/1 | 0/523 | 12 |  |
| rubocop__rubocop-13362 | yes | 0/3 | 0/37 | 13 |  |
| facebook__docusaurus-9897 | yes | 0/1 | 0/91 | 10 |  |
| tokio-rs__axum-682 | yes | 0/3 | 0/3 | 14 |  |
| google__gson-1014 | yes | 0/2 | 0/0 | 9 |  |
| redis__redis-10764 | yes | 0/1 | 0/19 | 13 |  |

Fisher exact test on 10/27 vs 25/27: two-sided p = 0.00003.

Of the 17 unresolved flagged tasks, 15 fail at the point the audit flagged (same test and, where the harness prints it, the same assertion text as the audit's alternative patch); 2 fail elsewhere (php-cs-fixer-7875, carbon-3041).
