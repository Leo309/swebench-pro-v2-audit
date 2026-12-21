Changed `unwrapMdxCodeBlocks` (packages/docusaurus-utils/src/markdownUtils.ts) so its two regexes accept `\r?\n` instead of only `\n`.
With CRLF files the ```mdx-code-block fences were not unwrapped, so imports inside them (e.g. TabItem) stayed in a code block and the component was undefined.
Original line endings are preserved in the output. Added a CRLF unit test in markdownUtils.test.ts.
Ambiguity: the issue's markdown is only a screenshot; I assumed it used an `mdx-code-block` wrapper, the one CRLF-sensitive preprocessing step I found. Not verified with a full site build.
