---
title: "How to learn with this site"
description: "How every page of OzarLand AI is built to help you learn, and three reading paths: from zero, the short path of eight pages, or from OpenStack."
tags: [learning-path, method]
---

# How to learn with this site

Every page follows the same pattern, so you always know where you are in it. This page explains the pattern and
suggests three reading paths.

> [!NOTE]
> **In one minute**
>
> - Each page teaches **one idea** and opens with a short summary of it.
> - Each page ends with **three questions** whose answers you can unfold.
> - **Three reading paths:** the whole path in order (about seven hours), a short path of eight pages
>   (about an hour and a half), or from step 3 if you already operate OpenStack.

## The parts of a page

| Part | What it gives you |
|---|---|
| **In one minute** | Three or four lines at the top: what you will understand, and why it matters to someone who runs infrastructure. |
| **Before you start** | The pages to read first, with a link. Nothing else is assumed. |
| **One idea per section** | Each section explains one thing, with a diagram or a comparison when the idea is abstract. |
| **Worked example** | A calculation done step by step, or a command explained line by line. A box **The city case** says where the example sits in [the case that runs through the site](the-city-case.md). |
| **Common mistakes** | What people often believe, and what is true instead. |
| **Check yourself** | Three questions. The answers are folded: try first, then open them. |
| **Go further** | The sources of the page, and the next page of the path. |

Each step ends with a **recap** page: what you can do now, five things to remember, and an exercise that uses the
pages of the step together.

Here is what a "Check yourself" question looks like:

??? question "Why does the site give the version of every piece of software it describes?"

    Because GPU support in OpenStack, in the drivers and in the serving tools changes from one release to the next. A
    statement that is true for one version can be false for the next one, so each statement says which version it
    was read in ([Conventions](conventions.md)).

## Three reading paths

**From zero.** Read the five steps in order. Steps 1 and 2 need no knowledge of AI or of GPUs; step 3 assumes you know
what a virtual machine is. With the reading times given on each step's first page, the whole path takes about seven
hours: plan it over several sittings, one step at a time.

**The short path.** Eight pages, about an hour and a half, for the essentials of each step:

| # | Page | What you take away | Time |
|---|---|---|---|
| 1 | [What a model is](../understand/what-is-a-model.md) | A model is a large file of numbers; its size is a multiplication | 10 min |
| 2 | [How a large language model answers](../understand/how-an-llm-answers.md) | One token at a time; memory bandwidth and the KV cache | 12 min |
| 3 | [How much memory a model needs](../hardware/memory-a-model-needs.md) | Weights plus KV cache: does it fit on the GPU | 15 min |
| 4 | [Sharing a GPU](../hardware/sharing-a-gpu.md) | Passthrough, vGPU and MIG compared | 12 min |
| 5 | [How a GPU reaches a guest](../gpus/four-ways.md) | The two Nova mechanisms and the four ways | 8 min |
| 6 | [Serve a model](../run/serve-a-model.md) | An inference server on a GPU instance, end to end | 10 min |
| 7 | [Size an inference platform](../run/size-a-platform.md) | From users to a number of GPUs, in three passes | 10 min |
| 8 | [Safety rules](../operators/safety-rules.md) | Seven rules for assistants and agents on production | 8 min |

**From OpenStack.** If you already operate OpenStack, start with [step 3, GPUs in OpenStack](../gpus/index.md): it
needs no knowledge of AI. When a page uses a word you do not know, the [Glossary](../reference/glossary.md) explains
it in two sentences and links to the page that explains it fully.

Step 4 is different: it counts in tokens, KV cache and requests in flight on every page. Before it, read these four
pages (about 45 minutes): [What a model is](../understand/what-is-a-model.md),
[How a large language model answers](../understand/how-an-llm-answers.md),
[From one user to many](../understand/from-one-user-to-many.md) and
[How much memory a model needs](../hardware/memory-a-model-needs.md).

## What this site does not do

- **It does not sell anything,** and it does not recommend a vendor. When a page needs an example, it names the product
  most operators meet, and says so.
- **It does not run experiments for you.** The pages are written from the source code and the documentation of each
  project. What only a test can confirm is said plainly, and the community is invited to report what it sees.

## Check yourself

??? question "You run OpenStack and have never used a GPU. Where do you start?"

    At [step 3, GPUs in OpenStack](../gpus/index.md), with the [Glossary](../reference/glossary.md) open. Before
    step 4, read the four pages of steps 1 and 2 listed under "From OpenStack".

??? question "Where are the answers to a page's questions?"

    Folded under each question, like this one. Try to answer before opening it.

??? question "What does a page say when it cannot confirm something without a test?"

    It says so plainly, in a **Not tested by us** box ([Conventions](conventions.md#where-it-comes-from)).
