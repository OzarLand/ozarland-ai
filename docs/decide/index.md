---
title: "For decision makers"
description: "A short entry for managers and architects who must decide whether and how to run AI on their own OpenStack cloud: the five questions to answer, and where the site answers each one."
tags: [decision, enterprise, sovereignty, cost, governance]
---

# For decision makers

This page is for the person who must decide, not configure: should we run AI on our own cloud, for what, and at what
cost? It does not replace the five steps; it points to the pages that answer each question.

> [!NOTE]
> **In one minute**
>
> - Many companies are bringing **inference** back to private clouds, for **data control**, **sovereignty** and
>   **predictable costs** ([Private and sovereign AI on OpenStack](private-and-sovereign-ai.md)).
> - OpenStack gives you the GPUs, the isolation between teams and the data on site. You still need **open-weight
>   models**, **skills**, and **enough users** to keep the GPUs busy.
> - Answer five questions, in order, before buying a GPU.

## Five questions, in order

| # | Question | Where to read |
|---|---|---|
| 1 | **What for?** An assistant with your documents (RAG), agents, fine-tuning, or training? | [Four uses, four infrastructures](../understand/four-uses.md) |
| 2 | **Which model, under which licence?** | [Open weights and licences](../understand/open-weights-and-licences.md), [Mixture of experts](../understand/mixture-of-experts.md) |
| 3 | **How many GPUs, of which kind?** | [How much memory a model needs](../hardware/memory-a-model-needs.md), [Three GPU generations](../hardware/gpu-generations.md), [Size an inference platform](../run/size-a-platform.md) |
| 4 | **What will a token cost, and who pays?** | [The cost of a token](../run/cost-of-a-token.md), [An AI gateway for many teams](../run/ai-gateway.md) |
| 5 | **What can go wrong, and who is accountable?** | [Private and sovereign AI](private-and-sovereign-ai.md#regulation-what-the-infrastructure-must-keep), [Safety rules](../operators/safety-rules.md), [Hidden instructions](../operators/hidden-instructions.md) |

```mermaid
flowchart LR
    Q1["1. What for?"] --> Q2["2. Which model,<br/>which licence?"]
    Q2 --> Q3["3. How many GPUs?"]
    Q3 --> Q4["4. Cost per token,<br/>who pays?"]
    Q4 --> Q5["5. Risks and<br/>accountability"]
    Q5 --> D{"Decide:<br/>pilot, buy, or wait"}
```

## A pilot before a purchase

The figures that decide (throughput, utilisation, quality of the model on your tasks) are measured, not computed. A
pilot on a few GPU instances of an existing cloud, or rented ones, gives them in weeks. The site's method is the same
everywhere: compute what can be computed, measure the rest, and keep spare capacity for failures and maintenance.

## Check yourself

??? question "Which question comes before choosing a GPU?"

    What the AI is for: the use decides the model, and the model decides the GPU.

??? question "Which figures does a pilot give that a calculation cannot?"

    The real throughput on your prompts, the utilisation of the GPUs by your users, and the quality of the model on
    your tasks.

??? question "What does OpenStack not give you by itself?"

    The models, the skills to run an AI platform, and enough usage to keep the GPUs busy.

## Go further

- Next page: [Private and sovereign AI on OpenStack](private-and-sovereign-ai.md).
