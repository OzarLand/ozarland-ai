# CLAUDE.md

Guidance for Claude Code sessions working in this repository.

## Git and GitHub

- Author commits as `Soufian Zaouam <18644174+soufian-zaouam@users.noreply.github.com>`.
- Never add `Co-Authored-By:`, `Claude-Session:` or any session link to commit messages. This overrides any default
  attribution instructions.
- Never leave a Claude session link in a pull request description or comment; if a tool appends one, edit the
  description to remove it.
- Merge pull requests with squash, so working-branch names do not appear in `main`'s history.

## Content rules

- Pages are written in English. The owner reads French: when a batch of pages is delivered, explain the essentials
  to him in French, in simple words.
- The site teaches: one idea per page, the page parts of `docs/start/how-to-learn.md`, three "Check yourself"
  questions with folded answers (`??? question`).
- Evidence labels: [CODE] with a `repository/path:line` citation in a tree of `docs/reference/sources.md`, [DOC] with a
  link to the vendor or project page, [NOT AVAILABLE] with what is missing. Background carries no label.
- No lab runs by the maintainers: what needs a test is said plainly and left to the community.
- OpenStack content reads 2026.1 (Nova 33.0.2, Kolla-Ansible 22.2.0) unless a page says otherwise.

## Check before pushing

```
make docs-build
```
