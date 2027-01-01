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
- One case runs through the site, the city's assistant (`docs/start/the-city-case.md`): worked examples that fit
  it open with a `> [!TIP]` box starting with `**The city case.**`, and keep its figures. Each step ends with a
  `recap.md` page. At least one of the three questions of a page is a calculation or a case, not recall.
- The style is the one of `docs/brand/README.md` in OzarLand/ozarland. No island, no mascot, no fictional world, in
  pictures or in words. `overrides/assets/stylesheets/portal.css` is the file of OzarLand Academy, copied as it is.
- Diagrams must fit the text column without sideways scrolling, at 1280 px and on a phone. On a phone a
  left-to-right flowchart is drawn top to bottom; when that is not enough, the diagram carries its own phone version:
  a `%% narrow:` line followed by that version, each line starting with `%% `
  (`overrides/assets/javascripts/portal-mermaid.js`).
- Sources: no citation and no [CODE] label in the text (owner's decision of 1 January 2027, so that an engineer
  reads the page). A page that reads code ends with one folded `??? abstract "Sources of this page"` block: per
  section, the `repository/path:line` citations, in a tree of `docs/reference/sources.md`. [DOC] with a link to the
  vendor or project page. What the sources do not establish is said in plain words, without a label.
- A step the maintainers did not run goes in a `> [!IMPORTANT]` box that starts with `**Not tested by us.**`, says
  in one sentence what was not run, and ends with `Tried it? [Tell us](…CONTRIBUTING.md).`
- No lab runs by the maintainers: what needs a test is said plainly and left to the community.
- OpenStack content reads 2026.1 (Nova 33.0.2, Kolla-Ansible 22.2.0) unless a page says otherwise.

## Check before pushing

```
make docs-build
```
