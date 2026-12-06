---
title: "Recap of step 4: the island's assistant from request to cost"
description: "Recap of step 4 of OzarLand AI: what you can do now, five things to remember about serving, and the island's assistant sized end to end, from the council's request to a cost per token."
tags: [inference, sizing, cost, recap, learning-path]
---

# Recap of step 4: the island's assistant from request to cost

> [!NOTE]
> **In one minute**
>
> - Step 4 turned GPU instances into a service: **serve, store, size, operate,** then the tools for several teams and several servers.
> - This recap follows the island's assistant **from the council's request to a cost per token,** with one figure from each step.
> - Every figure that is not computed is an assumption, and says so.

**Before you start.** The pages of [step 4](index.md), at least its four basics. This page is a summary: the explanations and the evidence are on the pages it
links to.

## What you can do now

- Start an inference server on a GPU instance and expose it safely.
- Keep one checked copy of each model, and a local copy on each server.
- Size a platform in three passes: memory, throughput, spare.
- Watch three layers, and plan maintenance with the users.
- Compute a cost per million tokens, and say what moves it.
- Say when a gateway, Kubernetes, DRA, distributed inference or a training network becomes useful.

## Five things to remember

| # | To remember | Where it is explained |
|---|---|---|
| 1 | **Replicas = ceil(peak requests ÷ capacity of one replica) + spare.** Memory is computed, capacity is measured | [Size an inference platform](size-a-platform.md) |
| 2 | **One reference copy in object storage, one local copy per server,** with checksums | [Store models and data](store-models-and-data.md) |
| 3 | **Three layers to watch:** OpenStack, the GPU (XID errors first), the service (latency, requests waiting) | [Operate it](operate-it.md) |
| 4 | **Cost per million tokens = yearly cost ÷ millions of tokens served.** Utilisation moves it most | [The cost of a token](cost-of-a-token.md) |
| 5 | **Two schedulers for one GPU:** Nova gives GPUs to instances, Kubernetes gives them to pods | [Kubernetes for AI](kubernetes-for-ai.md) |

## Bring it together: the island's case

Here is the whole case in one table ([the island's case](../start/the-island-case.md)). Each line uses one page.

| # | Question | Calculation | Result |
|---|---|---|---|
| 1 | How large is the model? | 8 × 10⁹ parameters × 2 bytes ([step 1](../understand/what-is-a-model.md#worked-example-the-size-of-a-model)) | 16 GB |
| 2 | How much memory for the peak? | 16 GB + 60 requests × 8,000 tokens × 128 KiB + 5 GB ([step 2](../hardware/memory-a-model-needs.md)) | about 84 GB: more than the 72 GB one GPU offers |
| 3 | How is the GPU given? | A whole GPU per instance, by PCI passthrough ([step 3](../gpus/choosing.md)) | Flavor with one A100 |
| 4 | How many requests per replica? | **Assumption:** the measurement keeps an acceptable speed up to 35 requests in flight | 35 |
| 5 | How many replicas? | ceil(60 ÷ 35) + 1 spare ([Size an inference platform](size-a-platform.md#worked-example-the-islands-assistant)) | 3 replicas of one GPU, on at least two hosts |
| 6 | What does a year cost? | **Assumption:** 45,000 € for the three GPUs, their share of the hosts, power and people | 45,000 € |
| 7 | How many tokens in a year? | **Assumptions:** 1,500 tokens per second per replica, two replicas counted (the third is the spare), busy 20 % of the time: 3,000 × 0.2 × 31,536,000 s | about 18,900 million tokens |
| 8 | What does a token cost? | 45,000 € ÷ 18,900 million ([The cost of a token](cost-of-a-token.md)) | about 2.40 € per million tokens |

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer measurement]. Lines 4, 6 and 7 are assumptions made for the
> exercise, not measurements or prices. Replace them with your own.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

Around these figures, Safa keeps the model in a bucket with its checksums, Maë gives each team a key and a quota of
tokens, and Ren watches the three layers.

## Check yourself

??? question "The measurement finally shows 25 requests per replica, not 35. How many GPUs does the island need?"

    ceil(60 ÷ 25) = 3 replicas, plus 1 spare = 4 replicas of one GPU. One figure measured instead of assumed adds a
    GPU: this is why the measurement comes before the purchase. Memory still fits: 25 requests take about 26 GB of
    KV cache, about 47 GB in total.

??? question "A second team runs a batch at night, and the GPUs are now busy 50 % of the time. What does a token cost?"

    3,000 × 0.5 × 31,536,000 ≈ 47,300 million tokens a year. 45,000 € ÷ 47,300 ≈ 0.95 € per million tokens: less
    than half the first price, with the same GPUs. Sharing the platform is the first way to lower the cost
    ([An AI gateway for many teams](ai-gateway.md)).

??? question "The council asks to raise the limit from 8,000 to 16,000 tokens per request. What do you check before saying yes?"

    The memory of a replica. The KV cache doubles: 30 requests of 16,000 tokens take about 63 GB, plus 16 GB of
    weights and 5 GB of overhead, about 84 GB. That no longer fits on one GPU. Either fewer requests per replica,
    and so more replicas, or two GPUs per replica. Then the throughput is measured again, because longer requests
    are slower.

## Go further

- Next step: [5. AI for operators](../operators/index.md).
- [The island's case](../start/the-island-case.md): the figures and the people.
- For the people who decide: [The business case](../decide/business-case.md) uses the same calculation.
