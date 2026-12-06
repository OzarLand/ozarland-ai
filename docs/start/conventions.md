---
title: "Conventions"
description: "The evidence labels of OzarLand AI, how sources and versions are given, what counts as background, and how commands are marked."
tags: [evidence, conventions]
---

# Conventions

Every statement an operator could act on says where it comes from, as in
[OzarLand Academy](https://academy.ozarland.com/). This page explains the labels.

> [!NOTE]
> **In one minute**
>
> - **Three labels:** [CODE], [DOC] and [NOT AVAILABLE] ([Evidence labels](#evidence-labels)). Code citations are
>   folded at the end of each section, so that the text stays readable.
> - **Background** (how a GPU or a model works in general) carries no label ([Background](#background)).
> - **Versions:** each step names the versions it reads; they are listed in [Sources](../reference/sources.md).

## Evidence labels

- **[CODE]** shown by a pinned source tree. In the text, the label is short and numbered, such as [CODE 3]. The
  citation is at the end of the section, in a folded block named "Sources of this section": the short name of the
  repository, the path in it and the lines, such as `nova/doc/source/admin/virtual-gpu.rst:96-101`. Documentation
  files that ship in a source tree count as sources of that tree, at that version.
- **[DOC]** stated by the documentation of a vendor or a project that is not read as source code (a GPU vendor's user
  guide, a release note), with a link to the page nearby. It is what the vendor says, not something the site checked.
- **[NOT AVAILABLE]** neither the sources nor the documentation establish it. The note in the label says what is
  missing, for example [NOT AVAILABLE: no source states the limit for this GPU model].

No statement of this site comes from a test run by its authors. When a test would settle a question, the page says so
in a box that always looks the same, **Not tested here**, with the [NOT AVAILABLE] label, and reports from the
community are welcome ([Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md)).

## Background

Some statements describe how things work in general: what a parameter of a model is, why a GPU runs thousands of
operations at once, what a token is. They are the same in every textbook, are not specific to a version, and carry no
label. A page says when a section is background. As soon as a statement says what OpenStack, a driver or a serving tool
does, it carries a label.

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
