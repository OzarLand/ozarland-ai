---
title: "From one user to many"
description: "How one GPU answers many users at once: batching and continuous batching, what it costs in KV cache memory, and the settings each request sends (temperature, top-p, maximum tokens)."
tags: [llm, batching, inference, kv-cache, sampling]
---

# From one user to many

> [!NOTE]
> **In one minute**
>
> - One user alone leaves most of a GPU idle. Serving software writes the next token of **many requests in the same
>   pass**: this is **batching**.
> - Batching raises the total output of the GPU. Its price is memory: **each request has its own KV cache**.
> - Each request also sends a few settings. One of them, the **maximum number of tokens**, matters for capacity.

**Before you start.** [How a large language model answers](how-an-llm-answers.md). This page is background
([Conventions](../start/conventions.md#background)).

## One user leaves the GPU idle

During decode, a GPU reads the weights once to write one token for one user. The reading takes almost all the time;
the arithmetic on each weight is small. Most of the GPU's cores wait for the memory.

## Batching: read once, write for everyone

Serving software uses that idle compute. It takes the requests that are waiting for their next token and runs them
through the model **together**: the weights are read once, and one token is written for each request.

```mermaid
flowchart TB
    subgraph ONE["One user at a time"]
        direction LR
        A1["Read the weights"] --> A2["1 token<br/>for user A"]
    end
    subgraph MANY["Batching"]
        direction LR
        B1["Read the weights<br/>once"] --> B2["1 token each<br/>for users A, B, C, D..."]
    end
    ONE ~~~ MANY
```

Each user gets tokens a little more slowly than alone, but the GPU produces many times more tokens in total. Two
words describe this, and the rest of the site uses them:

- **Tokens per second per user**: what one person sees.
- **Throughput**: the tokens per second the GPU produces for all users together.

## Continuous batching

Answers do not have the same length. If a batch had to finish together, a two-line answer would wait for a two-page
one. Serving software therefore lets requests **join and leave the batch at every turn of the loop**: a finished
answer frees its place at once, and a new request takes it. This is called *continuous batching*.

## The price is memory

Every request in the batch has its own conversation, so its own **KV cache**. The weights are shared; the caches are
not. The number of requests a GPU can serve at once is set by the memory left after the weights.

## Worked example: how many requests fit

> [!TIP]
> **On the island.** The council expects 60 requests at the busiest moment ([the island's
> case](../start/the-island-case.md)). Noor counts how many one GPU can hold: keep the result in mind for step 4.

An 8-billion-parameter model in BF16 on one 80 GB GPU, with the KV cache of
[How much memory a model needs](../hardware/memory-a-model-needs.md#the-kv-cache): 128 KiB per token.

1. **Memory the server may use:** 90 % of 80 GB = 72 GB (the default share of the serving software used in step 4).
2. **Weights and overhead:** 16 GB + about 5 GB = 21 GB.
3. **Left for the KV caches:** 72 − 21 = 51 GB.
4. **One request of up to 8,000 tokens:** 8,000 × 128 KiB ≈ 1.05 GB.
5. **Requests at once:** 51 ÷ 1.05 ≈ 48.

Memory allows about 48 requests in flight. Whether the answers stay fast enough with 48 at once is another question,
which only a measurement answers ([Size an inference platform](../run/size-a-platform.md)).

## What each request sets

At step 3 of the loop, "pick one token", the serving software follows settings that the application sends with each
request:

| Setting | What it does | Effect |
|---|---|---|
| Temperature | Sharpens or flattens the probabilities before picking | 0 always takes the most likely token: the same answer every time. Higher values give more varied answers |
| Top-p | Picks only among the most likely tokens whose probabilities add up to p | Cuts off unlikely tokens, even at a high temperature |
| Maximum tokens | Stops the loop after a number of tokens | Caps the length, the time and the cost of an answer |

For operations work (explaining a log, writing a runbook), applications usually ask for a low temperature: the same
question then gives the same answer, which is easier to check. For the platform, the maximum number of tokens is the
setting that counts: it bounds how long a request holds its place in the batch and how large its KV cache can grow.

## Common mistakes

- **"One GPU serves one user."** One GPU serves dozens of requests at once through batching; that is what makes
  serving affordable.
- **"Batching is free."** Each request brings its own KV cache: memory, not compute, usually sets the limit.
- **"The same question always gives the same answer."** Only at temperature 0. Otherwise the token is drawn at
  random among the likely ones.

## Check yourself

??? question "With the worked example's GPU and model, requests are limited to 4,000 tokens instead of 8,000. About how many fit at once?"

    Each request then needs about 0.52 GB of KV cache: 51 ÷ 0.52 ≈ 98 requests, twice as many.

??? question "Why does a short answer not wait for a long one in the same batch?"

    With continuous batching, a request leaves the batch as soon as its answer is finished, and another takes its
    place at the next turn of the loop.

??? question "Which per-request setting matters most for the capacity of a platform, and why?"

    The maximum number of tokens: it bounds the time a request stays in the batch and the size of its KV cache.

## Go further

- Next page: [Four uses, four infrastructures](four-uses.md).
- The memory arithmetic in full: [How much memory a model needs](../hardware/memory-a-model-needs.md).
