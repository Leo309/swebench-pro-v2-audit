Added `name` to DocumentDrop (and ExcerptDrop) so `{{ page.name }}` on posts/collection documents returns the filename (Document#basename), as it does for pages.
Ambiguity: documents commonly set `name:` in front matter (e.g. the docs' authors collection, `{{ author.name }}`); to avoid breaking that, front matter `name` wins and the filename is only the fallback.
ExcerptDrop overrides `name` because Excerpt has no `basename`; it resolves through the parent document.
Added two unit tests in test/test_drop.rb (filename default, front matter precedence).
