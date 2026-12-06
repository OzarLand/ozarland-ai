---
title: "How much memory a model needs"
description: "Work out the GPU memory a model needs: weights, KV cache, activations and overhead, with quantization, worked examples, and the same for fine-tuning and training."
tags: [gpu, memory, sizing, kv-cache, quantization]
---

# How much memory a model needs

> [!NOTE]
> **In one minute**
>
> - Serving needs memory for **the weights**, the **KV cache** of every request in flight, and some **overhead**.
> - Weights: parameters × bytes per parameter. KV cache: a fixed amount per token, times tokens, times users.
> - Fine-tuning and training need several times more than serving the same model.

**Before you start.** [What a model is](../understand/what-is-a-model.md) and
[How a large language model answers](../understand/how-an-llm-answers.md). The arithmetic is background
([Conventions](../start/conventions.md#background)); the figures of a real model come from its published configuration.

## The four parts

```
GPU memory needed = weights + KV cache + activations + overhead
```

| Part | What it is | How it grows |
|---|---|---|
| Weights | The parameters | Fixed for a model and a precision |
| KV cache | What the model keeps for each token already processed | With tokens per request × requests in flight |
| Activations | Intermediate results of the pass in progress | With the batch; small for serving |
| Overhead | The GPU runtime, the serving software, fragmentation | A few GB; serving software reserves a share of memory up front |

## Weights and quantization

Weights = parameters × bytes per parameter ([What a model is](../understand/what-is-a-model.md#worked-example-the-size-of-a-model)).
**Quantization** stores each weight with fewer bits:

| Model | BF16 (2 bytes) | 8-bit (1 byte) | 4-bit (0.5 byte) |
|---|---|---|---|
| 8 billion parameters | 16 GB | 8 GB | 4 GB |
| 70 billion parameters | 140 GB | 70 GB | 35 GB |

Quantization costs some quality. How much depends on the model and the method; test it on your own tasks.

## The KV cache

To write a token, a model looks back at every earlier token: this is attention
([How a large language model answers](../understand/how-an-llm-answers.md#the-context-window-and-the-kv-cache)). For
that, each earlier token leaves a **key** and a **value** in every layer. Each layer does this several times in
parallel, with groups called **heads**, and each head keeps a short list of numbers, its **head size**. The size per
token is therefore:

```
KV cache per token = 2 × layers × KV heads × head size × bytes per value
```

The 2 is for the key and the value. You do not need to understand heads further: read the four numbers in the
model's configuration and multiply.

These four numbers are in the published configuration of a model. Take a model **shaped like** a common 8-billion
parameter model: 32 layers, 8 KV heads, head size 128, values in 16 bits (2 bytes):

```
2 × 32 × 8 × 128 × 2 bytes = 131,072 bytes = 128 KiB per token
```

128 KiB is about 0.13 MB. This site counts memory in GB (billions of bytes), like GPU data sheets do.

| Context per request | KV cache for one request | For 20 requests at once |
|---|---|---|
| 4,000 tokens | 0.5 GB | 10.5 GB |
| 32,000 tokens | 4.2 GB | 84 GB |
| 128,000 tokens | 16.8 GB | 336 GB |

With long contexts and many users, the KV cache becomes larger than the weights.

## Worked example: does it fit on one 80 GB GPU?

> [!TIP]
> **On the island.** Before opening [the assistant](../start/the-island-case.md) to everyone, the island tries it
> with a first group: 20 requests at once. Noor counts the memory.

Serve the 8B model above in BF16, for 20 users at once, with up to 8,000 tokens each:

1. Weights: 8 × 10⁹ × 2 bytes = 16 GB.
2. KV cache: 128 KiB × 8,000 tokens × 20 users ≈ 21 GB.
3. Activations and overhead: say 5 GB.
4. Total: about 42 GB. It fits on one 80 GB GPU, with room for more users.

```mermaid
pie showData
    title GB of GPU memory, 8B model, 20 users, 8,000 tokens each
    "Weights (BF16)" : 16
    "KV cache" : 21
    "Activations and overhead" : 5
    "Free on an 80 GB GPU" : 38
%% narrow:
%% xychart-beta
%%     title "GB of GPU memory: 8B model, 20 users"
%%     x-axis ["Weights", "KV cache", "Overhead", "Free"]
%%     y-axis "GB" 0 --> 40
%%     bar [16, 21, 5, 38]
```

The same users on a 70B model in BF16 need 140 GB of weights alone: at least two 80 GB GPUs, before the KV cache.

## What serving software does to these numbers

Serving software has tricks that change the KV cache part, the one that grows with users:

| Technique | What it does | Effect on memory |
|---|---|---|
| Paged KV cache | Stores the cache in small blocks allocated as tokens arrive, instead of reserving the longest context for every request | Little memory wasted; more requests fit. Introduced by vLLM's PagedAttention ([paper](https://arxiv.org/abs/2309.06180)) |
| Prefix caching | Shares the cache of a common beginning (a long system prompt, the same documents) between requests | The shared part is stored once |
| KV cache quantization | Stores keys and values in 8 bits instead of 16 | Halves the cache, with a possible small loss of quality |
| Limiting the context | Caps the tokens per request (`--max-model-len` in vLLM) | Bounds the worst case |

They change the result of the worked example, not the method: compute the weights, then what is left for the cache,
then measure ([Size an inference platform](../run/size-a-platform.md)).

## Fine-tuning and training

Training keeps much more than the weights. With the usual mixed-precision method and the Adam optimiser, each parameter
costs about **16 bytes** (16-bit weights and gradients, and a 32-bit copy of the weights with two optimiser values),
before activations:

| Job, for an 8B model | Rough memory |
|---|---|
| Serving in BF16 | 16 GB + KV cache |
| LoRA fine-tuning on BF16 weights | 16 GB + small extras + activations |
| Full fine-tuning or training | 8 × 10⁹ × 16 bytes = 128 GB + activations, spread over several GPUs |

## Common mistakes

- **"The model is 16 GB, so a 16 GB GPU is enough."** Nothing is left for the KV cache and the runtime: it will
  refuse long contexts or more than one user.
- **"Serving software uses only what it needs."** Many servers reserve most of the GPU memory at start-up for their KV
  cache. A GPU that looks full may be serving very little.
- **"Quantization is free."** It saves memory at a cost in quality, which you must measure.

## Check yourself

??? question "How much memory do the weights of a 70B model need in 4-bit?"

    70 × 10⁹ × 0.5 bytes = 35 GB.

??? question "Using 128 KiB per token, how much KV cache do 10 users with 32,000 tokens each need?"

    128 KiB × 32,000 × 10 ≈ 42 GB.

??? question "Why does full fine-tuning of an 8B model not fit on one 80 GB GPU?"

    At about 16 bytes per parameter, the training state alone is about 128 GB, before activations.

## Go further

- Next page: [Linking GPUs](linking-gpus.md).
- The 16 bytes per parameter: [ZeRO: Memory Optimizations Toward Training Trillion Parameter Models](https://arxiv.org/abs/1910.02054), section 3.1.
