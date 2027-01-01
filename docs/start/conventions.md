---
title: "Conventions"
description: "How OzarLand AI names its sources and versions, what counts as background, and how commands are marked."
tags: [evidence, conventions]
---

# Conventions

Every statement an operator could act on says where it comes from, as in
[OzarLand Academy](https://academy.ozarland.com/). This page explains how.

> [!NOTE]
> **In one minute**
>
> - **Sources:** one folded list at the bottom of each page, *Sources of this page* ([Where it comes from](#where-it-comes-from)).
> - **Vendor statements** carry [DOC] and a link. What nobody tested is said in a **Not tested by us** box.
> - **Versions:** each step names the versions it reads; they are listed in [Sources](../reference/sources.md).

## Where it comes from

- **Source code.** The text stays free of citations. Each page that reads code ends with a folded block, *Sources of
  this page*: section by section, the short name of the repository, the path in it and the lines, such as
  `nova/doc/source/admin/virtual-gpu.rst:96-101`. Documentation files that ship in a source tree count as sources of
  that tree, at that version.
- **[DOC]** stated by the documentation of a vendor or a project that is not read as source code (a GPU vendor's user
  guide, a release note), with a link to the page nearby. It is what the vendor says, not something the site checked.
- **Not known.** What neither the sources nor the documentation establish is said in the sentence, in plain words.

No statement of this site comes from a test run by its authors. When a test would settle a question, the page says so
in a box that always looks the same, **Not tested by us**, and asks you to tell us if you tried
([Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md)).

## Background

Some statements describe how things work in general: what a parameter of a model is, why a GPU runs thousands of
operations at once, what a token is. They are the same in every textbook and are not specific to a version. A page says when a section is
background. What OpenStack, a driver or a serving tool does is read in the sources of the page.

## Versions

Each step names the release it reads. Step 3 reads OpenStack 2026.1, the default release of
[OzarLand Academy](https://academy.ozarland.com/), and adds a "What changes in 2026.2" box where the next release
differs. [Sources](../reference/sources.md) lists every tree and document with its version.

## Commands

- A command is **read-only** unless the page says otherwise; a command that changes something is named as a change in
  the text.
- Angle brackets mark what you replace: `<flavor name>`.

## Language

The pages are written in English, in short sentences, so that machine translation into any language stays accurate.
