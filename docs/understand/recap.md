---
title: "Recap of step 1: what you know about models"
description: "Recap of step 1 of OzarLand AI: what you can do now, five things to remember about models, and an exercise on the island's assistant that uses them together."
tags: [ai, llm, recap, learning-path]
---

# Recap of step 1: what you know about models

> [!NOTE]
> **In one minute**
>
> - Step 1 gave you the words: **weights, tokens, KV cache, batching,** and the four uses of AI.
> - Two calculations are enough to judge a model before hosting it: **its size,** and **its top speed for one user.**
> - The exercise below applies both to the island's assistant.

**Before you start.** The pages of [step 1](index.md). This page is a summary: the explanations and the evidence are on the pages it
links to.

## What you can do now

- Say what a model is, and tell training from inference.
- Compute the size of a model's weights from its parameters and its precision.
- Explain why an answer comes one token at a time, and why memory bandwidth limits its speed.
- Explain how one GPU answers many users at once, and what that costs in memory.
- Tell training, fine-tuning, RAG and agents apart, and say what each asks of the infrastructure.
- Check a model licence before anyone downloads the model.

## Five things to remember

| # | To remember | Where it is explained |
|---|---|---|
| 1 | **Size of the weights = parameters × bytes per parameter.** 8 billion parameters in BF16 (2 bytes) = 16 GB | [What a model is](what-is-a-model.md#worked-example-the-size-of-a-model) |
| 2 | **Top speed for one user = memory bandwidth ÷ size of the weights.** 3,350 GB/s ÷ 16 GB ≈ 210 tokens per second | [How a large language model answers](how-an-llm-answers.md#worked-example-why-bandwidth-sets-the-speed) |
| 3 | **Every request in flight has its own KV cache.** Memory, not compute, usually limits how many requests one GPU holds: about 48 in the example | [From one user to many](from-one-user-to-many.md#worked-example-how-many-requests-fit) |
| 4 | **Four uses, four infrastructures.** Most private clouds serve models and add retrieval (RAG); few train | [Four uses, four infrastructures](four-uses.md) |
| 5 | **Open weights are not always open source.** The licence says who may use the model, and for what | [Open weights and licences](open-weights-and-licences.md) |

## Bring it together: the island's case

The council wants an assistant that answers from the island's runbooks ([the island's case](../start/the-island-case.md)). LUMO brings
three questions back from the library. Answer each one before you unfold it.

The island's GPU reads its memory at 3,350 GB/s and has 80 GB of memory. Two models are on the table: the model of 8
billion parameters in BF16, and a model of 70 billion parameters stored in 4 bits (half a byte per parameter).

## Check yourself

??? question "How large are the weights of each model, and does each fit on one 80 GB GPU?"

    8 × 10⁹ × 2 bytes = 16 GB, and 70 × 10⁹ × 0.5 byte = 35 GB. Both fit. The larger one leaves less room for the KV
    caches of the requests: step 2 counts that room.

??? question "What is the top speed of each model for one user alone, and what does it tell the council?"

    3,350 ÷ 16 ≈ 210 tokens per second for the small model, and 3,350 ÷ 35 ≈ 96 for the large one. The large model
    is at best half as fast for each person. These are upper limits, not measurements: the real speed is measured in
    step 4.

??? question "The council asks whether the model must be trained on the island's runbooks. What do you answer?"

    No. The request is to answer from the runbooks and to cite them: that is retrieval (RAG), not training. The
    model is served as it is, and the right passages are put in front of it with each question. No training
    cluster is needed, and a changed runbook is indexed again in minutes.

## Go further

- Next step: [2. The hardware](../hardware/index.md), starting with [Why GPUs](../hardware/why-gpus.md).
- [The island's case](../start/the-island-case.md): the figures and the people.
