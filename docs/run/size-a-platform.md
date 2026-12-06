---
title: "Size an inference platform"
description: "From a model, a number of users and a context length to a number of GPUs: memory first, then throughput, then spare capacity, with a worked example."
tags: [inference, sizing, capacity, gpu, kv-cache]
---

# Size an inference platform

> [!NOTE]
> **In one minute**
>
> - Size in three passes: **does it fit** (memory), **is it fast enough** (throughput), **does it survive** a failure
>   or a maintenance (spare capacity).
> - Memory is computed; throughput must be **measured** on your model and GPU, because it depends on too many things to
>   guess.
> - Count GPUs per **replica** (one copy of the model), then replicas.

**Before you start.** [How much memory a model needs](../hardware/memory-a-model-needs.md) and
[Serve a model](serve-a-model.md). This page is background arithmetic ([Conventions](../start/conventions.md#background)).

## The questions to ask first

| Question | Why |
|---|---|
| Which model, and at which precision? | Weights in GPU memory |
| How many users at the same time (not in total)? | KV cache and throughput |
| How long are the contexts (question, documents, history)? | KV cache per request |
| What answer speed is acceptable? | Throughput per user |
| What happens if one GPU host fails? | Spare replicas |

```mermaid
flowchart TB
    IN["Model, precision,<br/>peak concurrent requests,<br/>context length"] --> P1["Pass 1: memory<br/>GPUs per replica<br/>(computed)"]
    P1 --> P2["Pass 2: throughput<br/>requests per replica<br/>(measured)"]
    P2 --> P3["Pass 3: replicas<br/>+ spare for failure<br/>and maintenance"]
    P3 --> OUT["Number of GPUs,<br/>spread over hosts"]
```

"500 users" usually means a few dozen requests in flight at the same moment. Ask for the peak of **concurrent
requests**, or measure it on a pilot.

## Pass 1: memory, per replica

```text
GPUs per replica = ceil( (weights + KV cache at peak + overhead) / (GPU memory × usable share) )
```

The usable share is what the server may take: 0.9 by default for vLLM ([Serve a model](serve-a-model.md)). If a model
needs more than one GPU, the GPUs of a replica must be in **one instance**, linked as fast as possible
([Linking GPUs](../hardware/linking-gpus.md)).

## Pass 2: throughput, measured

Throughput is the number of tokens the replica produces per second, for all users together. It depends on the model,
the GPU, the precision, the server, the batch, and the lengths of questions and answers. Measure it:

1. Start one replica on the target GPU.
2. Replay requests shaped like the real ones, increasing the number in flight.
3. Note, for each level, the tokens per second per user and the time to the first token.
4. Keep the highest level that still meets the acceptable speed: that is the **capacity of one replica**.

vLLM ships benchmarking tools for this; see its documentation.

## Pass 3: replicas and spare

```text
replicas = ceil( peak concurrent requests / capacity of one replica ) + spare
```

Spare is at least one replica if a GPU host can fail or be drained; more if GPU hosts hold several replicas each.
Remember that maintenance of GPU instances means restarts ([Lifecycle](../gpus/lifecycle.md)).

## Worked example: the island's assistant

> [!TIP]
> **On the island.** This is the centre of [the island's case](../start/the-island-case.md). Noor, who keeps the
> inventory, turns the council's request into a number of GPUs.

The assistant of the island: an 8-billion-parameter model in BF16, peak of 60 concurrent requests, up to 8,000 tokens
each, on 80 GB GPUs.

1. **Memory per replica.** Weights 16 GB; KV cache at 128 KiB per token × 8,000 × 60 ≈ 63 GB; overhead 5 GB. Total
   about 84 GB: more than the 72 GB usable (0.9 × 80) on one GPU. Either two GPUs per replica, or two replicas of one
   GPU each taking half the requests (30 each: about 31 GB of KV cache, about 52 GB in total, which fits).
2. **Throughput.** Say the measurement shows one replica keeps an acceptable speed up to 35 requests in flight.
3. **Replicas.** ceil(60 / 35) = 2, plus 1 spare = **3 replicas of one GPU**, on at least two GPU hosts.

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer measurement]. The figure of 35 is an assumption for the example,
> not a measurement: measure your own.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Inputs that move the result most

| Change | Effect on the number of GPUs |
|---|---|
| Context per request doubled | KV cache doubled: fewer requests per replica, sometimes more GPUs per replica |
| 4-bit weights instead of BF16 | Weights divided by four: more memory for the cache, sometimes one GPU instead of two; check the quality on your tasks |
| A model twice as large | Weights doubled, and usually slower tokens: both passes get worse |
| Peak concurrency doubled | Replicas roughly doubled, once memory and throughput per replica are fixed |
| A faster GPU generation | More throughput per replica; memory per GPU decides whether the replica shape changes |

Re-run the three passes whenever one of these inputs changes: model, precision, context and peak are product decisions,
and each one has a cost in GPUs.

## Common mistakes

- **Sizing from total users.** Concurrency, not head count, drives memory and throughput.
- **Forgetting the KV cache.** With long contexts it is larger than the weights.
- **No spare.** The first host failure or maintenance makes the service slow or unavailable.
- **Splitting a model over GPUs in different instances.** The link between instances is far slower than NVLink.

## Check yourself

??? question "Same model and GPUs as the island's assistant, but the peak is 100 requests, and the measurement gives 35 requests per replica. How many replicas, and does one replica still fit on one GPU?"

    ceil(100 ÷ 35) = 3, plus 1 spare = 4 replicas. Memory of one replica: 16 GB of weights, 35 requests × about 1 GB
    of KV cache ≈ 37 GB, 5 GB of overhead: about 58 GB, under the 72 GB usable. The KV cache is the part that
    grows with the requests in flight.

??? question "Why is throughput measured and not computed?"

    It depends on the model, GPU, precision, server, batch and request lengths together; only a test on the real
    combination gives a reliable figure.

??? question "Why add a spare replica?"

    To keep the service up when a GPU host fails or is drained for maintenance.

## Go further

- Next page: [Operate it](operate-it.md).
