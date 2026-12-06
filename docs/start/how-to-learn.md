---
title: "How to learn with this site"
description: "How every page of OzarLand AI is built to help you learn, and two reading paths: from zero, or from OpenStack."
tags: [learning-path, method]
---

# How to learn with this site

Every page follows the same pattern, so you always know where you are in it. This page explains the pattern and
suggests two reading paths.

> [!NOTE]
> **In one minute**
>
> - Each page teaches **one idea** and opens with a short summary of it.
> - Each page ends with **three questions** whose answers you can unfold.
> - **Newcomers to AI** read the steps in order; **OpenStack engineers** can start at step 3 and come back to steps 1
>   and 2 when a word is unclear.

## The parts of a page

| Part | What it gives you |
|---|---|
| **In one minute** | Three or four lines at the top: what you will understand, and why it matters to someone who runs infrastructure. |
| **Before you start** | The pages to read first, with a link. Nothing else is assumed. |
| **One idea per section** | Each section explains one thing, with a diagram or a comparison when the idea is abstract. |
| **Worked example** | A calculation done step by step, or a command explained line by line. |
| **Common mistakes** | What people often believe, and what is true instead. |
| **Check yourself** | Three questions. The answers are folded: try first, then open them. |
| **Go further** | The sources of the page, and the next page of the path. |

Here is what a "Check yourself" question looks like:

??? question "Why does the site give the version of every piece of software it describes?"

    Because GPU support in OpenStack, in the drivers and in the serving tools changes from one release to the next. A
    statement that is true for one version can be false for the next one, so each statement says which version it
    was read in ([Conventions](conventions.md)).

## Two reading paths

**From zero.** Read the five steps in order. Steps 1 and 2 need no knowledge of AI or of GPUs; step 3 assumes you know
what a virtual machine is.

**From OpenStack.** If you already operate OpenStack, start with [step 3, GPUs in OpenStack](../gpus/index.md). When a
page uses a word you do not know, the [Glossary](../reference/glossary.md) explains it in two sentences and links to
the page of steps 1 or 2 that explains it fully.

## What this site does not do

- **It does not sell anything,** and it does not recommend a vendor. When a page needs an example, it names the product
  most operators meet, and says so.
- **It does not run experiments for you.** The pages are written from the source code and the documentation of each
  project. What only a test can confirm is said plainly, and the community is invited to report what it sees.

## Check yourself

??? question "You run OpenStack and have never used a GPU. Where do you start?"

    At [step 3, GPUs in OpenStack](../gpus/index.md), with the [Glossary](../reference/glossary.md) open for the words
    of steps 1 and 2.

??? question "Where are the answers to a page's questions?"

    Folded under each question, like this one. Try to answer before opening it.

??? question "What does a page say when it cannot confirm something without a test?"

    It says so plainly, with the [NOT AVAILABLE] label ([Conventions](conventions.md#evidence-labels)).
