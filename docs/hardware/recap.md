---
title: "Recap of step 2: what you know about the hardware"
description: "Recap of step 2 of OzarLand AI: what you can do now, five things to remember about GPUs and their memory, and an exercise on the island's assistant."
tags: [gpu, memory, recap, learning-path]
---

# Recap of step 2: what you know about the hardware

> [!NOTE]
> **In one minute**
>
> - Step 2 gave you two numbers to read on any GPU: **its memory** (does the model fit?) and **its memory bandwidth** (how fast does it answer?).
> - Serving memory is a sum: **weights + KV cache of every request + overhead.**
> - The exercise below checks whether the island's assistant fits on one GPU when its use grows.

**Before you start.** The pages of [step 2](index.md). This page is a summary: the explanations and the evidence are on the pages it
links to.

## What you can do now

- Read a GPU data sheet and find the two numbers that matter for serving.
- Compute the memory a model needs to serve a given number of requests.
- Say when GPUs must be linked, inside a server and between servers.
- Tell passthrough, time-sliced vGPU and MIG apart, and say what each gives up.
- Name the layers of software between a GPU and a model, and who installs each.

## Five things to remember

| # | To remember | Where it is explained |
|---|---|---|
| 1 | **Memory = weights + KV cache + overhead.** The server uses about 90 % of the GPU: 72 GB of an 80 GB GPU | [How much memory a model needs](memory-a-model-needs.md) |
| 2 | **KV cache = size per token × tokens × requests.** 128 KiB per token for the 8B model: about 1 GB for a request of 8,000 tokens | [How much memory a model needs](memory-a-model-needs.md#the-kv-cache) |
| 3 | **From 80 GB to 288 GB per GPU in four years,** and from 3.35 to 22 TB/s of bandwidth: the generation changes the sizing | [Four GPUs, three generations](gpu-generations.md) |
| 4 | **Inside a server, NVLink; between servers, an RDMA network.** Serving a model that fits in one server rarely needs the network | [Linking GPUs](linking-gpus.md) |
| 5 | **Whole GPU, shared in turns, or cut in slices:** passthrough, time-sliced vGPU, MIG | [Sharing a GPU](sharing-a-gpu.md) |

## Bring it together: the island's case

The first trial of the assistant, with 20 requests at once, used about 42 GB
([worked example](memory-a-model-needs.md#worked-example-does-it-fit-on-one-80-gb-gpu)). The trial goes well, and two
things change ([the island's case](../start/the-island-case.md)): 30 requests at once, and whole runbooks pasted into the questions, so up
to 16,000 tokens per request. Noor counts again, for the same 8B model in BF16 on one 80 GB GPU.

## Check yourself

??? question "How much memory do the 30 requests need, and does it fit on one GPU?"

    KV cache for one request: 16,000 × 128 KiB ≈ 2.1 GB. For 30 requests: about 63 GB. With 16 GB of weights and
    5 GB of overhead, the total is about 84 GB. The server may use 72 GB: it does not fit.

??? question "Noor has three ideas: weights in 8 bits, a limit of 8,000 tokens per request, or a second GPU. Which ones work?"

    - **8-bit weights:** the weights go from 16 to 8 GB, the total to about 76 GB. Still too much: the KV cache is
      the large part, not the weights.
    - **A limit of 8,000 tokens:** the KV cache is halved to about 31 GB, the total is about 52 GB. It fits, if
      people accept shorter questions.
    - **A second GPU with a second copy of the model:** each copy takes 15 requests, about 31 GB of KV cache, about
      52 GB in total. It fits, and it costs one more GPU.

    Context length is a product decision with a price in GPUs.

??? question "Should the island cut its GPUs into vGPUs or MIG slices for this assistant?"

    No. One copy of the model with its requests already uses most of a GPU, so there is nothing left to share. The
    instance gets the whole GPU by passthrough, and the sharing between people happens in the serving software,
    through batching. vGPUs and MIG are for many small users of one GPU.

## Go further

- Next step: [3. GPUs in OpenStack](../gpus/index.md).
- [The island's case](../start/the-island-case.md): the figures and the people.
