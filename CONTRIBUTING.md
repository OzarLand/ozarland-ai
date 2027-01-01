# Contributing

Thank you for helping. The smallest contributions are the most useful:

1. **Report what you saw.** If a page says something that does not match your platform, or something only a test can
   confirm, open an issue with your versions (OpenStack, driver, GPU model) and what you observed.
2. **Fix an error.** Open a pull request that changes the page and says where the correct information comes from.
3. **Propose a page.** Open an issue first, with the step it belongs to and what a reader will understand.

## Rules for a page

- English, short sentences, one idea per page.
- The parts of a page: "In one minute", "Before you start", sections with one idea each, a worked example, common
  mistakes, "Check yourself" (three questions with folded answers), "Go further". See
  [How to learn with this site](docs/start/how-to-learn.md).
- Every statement an operator could act on has a source and names its version: code citations in the folded
  *Sources of this page* block at the bottom, [DOC] with a link for vendor statements
  ([Conventions](docs/start/conventions.md)).
- Links between pages are relative links to the `.md` file.
- No vendor recommendation, no prices.

## Before a pull request

```
make docs-build
```

The build is strict: a broken link or anchor fails it, here and in CI.
