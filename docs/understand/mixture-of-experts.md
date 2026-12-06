---
title: "Mixture of experts"
description: "What a mixture-of-experts (MoE) model is, why most large open models of 2026 are built this way, and what it changes for GPU memory, speed and the network."
tags: [llm, moe, inference, gpu-memory]
---

# Mixture of experts

> [!NOTE]
> **In one minute**
>
> - A **mixture-of-experts** (MoE) model holds many blocks of weights, the *experts*, and uses only a few of them for
>   each token.
> - Its size is two numbers: **total parameters** decide the GPU memory, **active parameters** decide the decode speed.
> - Most large open models published in 2025 and 2026 are MoE models. They need a lot of memory, sometimes more than one
>   server, but answer fast for their size.

**Before you start.** [How a large language model answers](how-an-llm-answers.md). This page is background
([Conventions](../start/conventions.md#background)), except the figures marked [DOC].

## Dense models: every weight, every token

In a **dense** model, each layer multiplies every token by all of its weights. A dense 70B model reads 70 billion
parameters for every token it writes. Its memory and its speed follow the same number.

## Experts and a router

A mixture-of-experts model replaces part of each layer by many smaller blocks of weights, the **experts**, and a small
**router**. For each token, the router scores the experts and sends the token to a few of them; the others do nothing
for that token. The next token may go to other experts.

```mermaid
flowchart TB
    T["Token"] --> R{"Router<br/>picks a few experts"}
    R -->|"chosen"| E1["Expert 3"]
    R -->|"chosen"| E2["Expert 17"]
    R -. "not used<br/>for this token" .-> E3["Experts 1, 2, 4...<br/>(still in GPU memory)"]
    E1 --> S["Combined result"]
    E2 --> S
    S --> N["Next layer"]
%% narrow:
%% flowchart TB
%%     T["Token"] --> R{"Router<br/>picks a few<br/>experts"}
%%     R -->|"chosen"| E1["Expert 3"]
%%     R -->|"chosen"| E2["Expert 17"]
%%     R -. "not used" .-> E3["Experts<br/>1, 2, 4...<br/>(still in<br/>GPU memory)"]
%%     E1 --> S["Combined result"]
%%     E2 --> S
%%     S --> N["Next layer"]
```

"Expert" is a technical name: an expert is not a specialist of a subject that a person could name. The router learns
during training which experts suit which tokens.

## Two numbers instead of one

| Number | What it is | What it sets for the infrastructure |
|---|---|---|
| **Total parameters** | All the weights, every expert included | GPU memory: every expert must be loaded, because any token may need it |
| **Active parameters** | The weights used for one token | Decode speed and compute per token |

OpenAI's gpt-oss models show the gap. gpt-oss-120b has 117 billion parameters, 5.1 billion active per token, and fits
on one 80 GB GPU [DOC: [gpt-oss-120b model card](https://huggingface.co/openai/gpt-oss-120b)]. gpt-oss-20b has 21
billion parameters, 3.6 billion active, and runs within 16 GB of memory
[DOC: [gpt-oss-20b model card](https://huggingface.co/openai/gpt-oss-20b)]. Both fit thanks to 4-bit weights for the
experts (MXFP4), as their cards say.

A model name often carries both numbers: in `Qwen3.5-35B-A3B`, "35B" is the total and "A3B" means about 3 billion
active [DOC: [Qwen on Hugging Face](https://huggingface.co/Qwen)].

## Worked example: memory and speed of an MoE model

Take an MoE model of 120 billion parameters, 5 billion active, stored in 4 bits (0.5 byte per parameter), on one
80 GB GPU that reads its memory at 3,350 GB/s (an H100 SXM, as in
[How a large language model answers](how-an-llm-answers.md#worked-example-why-bandwidth-sets-the-speed)):

1. **Memory for the weights:** 120 × 10⁹ × 0.5 byte = 60 GB. It fits on one 80 GB GPU, with 20 GB left for the KV
   cache and the overhead.
2. **Weights read per token:** 5 × 10⁹ × 0.5 byte = 2.5 GB.
3. **Upper limit of decode speed for one user:** 3,350 ÷ 2.5 ≈ 1,340 tokens per second.

A dense 120B model in 4 bits would need the same 60 GB on the same GPU, but would read all 60 GB per token:
3,350 ÷ 60 ≈ 56 tokens per second at best. Same memory, same GPU, and an upper limit 24 times higher: the MoE model
needs the memory of a large model and answers at the speed of a small one. Real servers reach much less than these
limits; the ratio is what matters.

## What it changes on a cloud

- **Memory first.** Size an MoE model on its total parameters, then add the KV cache
  ([How much memory a model needs](../hardware/memory-a-model-needs.md)).
- **Larger than one server.** The largest MoE models of 2026 have more than a trillion parameters. They are spread
  over many GPUs, often by placing different experts on different GPUs (*expert parallelism*). Tokens then travel
  between GPUs at every layer, and between servers when the GPUs are in several servers: the network becomes part of
  serving ([Distributed inference](../run/distributed-inference.md)).
- **Uneven load.** Some experts are chosen more often than others. Serving software balances them; it is one more
  reason to measure rather than compute the throughput ([Size an inference platform](../run/size-a-platform.md)).

## Common mistakes

- **"A 120B MoE model needs a small GPU because only 5B are active."** Every expert must be in GPU memory. The active
  number sets speed, not memory.
- **"Experts are topics: one for code, one for French."** The router learns its own split; it does not follow topics a
  person would choose.
- **"MoE is always cheaper."** It is cheaper per token for its quality, but it needs more memory than a dense model of
  the same speed, and sometimes a fast network.

## Check yourself

??? question "An MoE model has 60 billion parameters, 4 billion of them active, stored in 8 bits. How much memory do its weights need, and what is its top speed for one user on a GPU that reads 3,350 GB/s?"

    Memory follows the **total**: 60 × 10⁹ × 1 byte = 60 GB. Speed follows the **active** part: 4 GB are read for each
    token, so at most 3,350 ÷ 4 ≈ 840 tokens per second. A dense model of the same 60 GB would stop near
    3,350 ÷ 60 ≈ 56.

??? question "Why does gpt-oss-120b answer much faster than a dense model of 117 billion parameters?"

    Because only 5.1 billion parameters are active for each token: decode reads those, not all 117 billion.

??? question "When does an MoE model make the network between servers matter for serving?"

    When the model is larger than one server and its experts are spread over GPUs in several servers: tokens then
    travel between servers at every layer.

## Go further

- The model cards: [gpt-oss-120b](https://huggingface.co/openai/gpt-oss-120b), [gpt-oss-20b](https://huggingface.co/openai/gpt-oss-20b).
- Next page: [Models that think](models-that-think.md).
