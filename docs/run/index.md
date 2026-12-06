---
title: "4. Run AI on OpenStack"
description: "Step 4 of OzarLand AI: serve a model on a GPU instance, size an inference platform, Kubernetes on GPU instances, store models and data, train across servers, operate it."
tags: [inference, kubernetes, openstack, training, operations, learning-path]
---

# 4. Run AI on OpenStack

<figure class="oz-scene"><img src="../assets/images/scenes/harbour-banner.webp" width="1400" height="350" alt="A harbour with a tall ship at the quay and a stone gate under banners."><figcaption>The harbour, where models are loaded and served to the island.</figcaption></figure>

With GPU instances in place, the questions become practical: how to serve a model to users, how many GPUs that
takes, where to keep the models, how to train on several servers, and how to keep it all running.

> [!NOTE]
> **In one minute**
>
> - An **inference server** (vLLM here) loads a model on the GPU and answers many users at once, through an
>   OpenAI-compatible API.
> - Size in three passes: memory (computed), throughput (measured), spare capacity (for failures and maintenance).
> - Beyond one server per model, **distributed inference** (llm-d) and **DRA** in Kubernetes take over, with a fast
>   network between instances.
> - Watch three layers: OpenStack, the GPU (XID errors first), and the service (latency, requests waiting).

> [!TIP]
> **Coming straight from step 3?** This step counts in tokens, KV cache and requests in flight. Read these four pages
> first (about 45 minutes): [What a model is](../understand/what-is-a-model.md),
> [How a large language model answers](../understand/how-an-llm-answers.md),
> [From one user to many](../understand/from-one-user-to-many.md) and
> [How much memory a model needs](../hardware/memory-a-model-needs.md).

**Where this step sits.** A question goes down these five layers; this step is the highlighted one
([the whole picture](../index.md#the-whole-picture)).

```mermaid
flowchart LR
    S5["5. Assistants<br/>for operators"] --> S4["4. The service<br/>that answers"] --> S1["1. The model"] --> S3["3. OpenStack<br/>gives the GPU"] --> S2["2. The GPU"]
    classDef here fill:#f3e3c3,stroke:#6b4220,stroke-width:3px,color:#152a50
    class S4 here
```

**The basics.** Enough for one model served to one company.

| Page | What you will understand | Reading time |
|---|---|---|
| [Serve a model](serve-a-model.md) | The pieces from GPU to HTTP, vLLM in one command, exposing it safely. | 10 min |
| [Store models and data](store-models-and-data.md) | Block, object and shared storage, start time, a model catalogue. | 8 min |
| [Size an inference platform](size-a-platform.md) | Memory, throughput and spare, with a worked example. | 10 min |
| [Operate it](operate-it.md) | What to watch, typical failures, maintenance windows. | 10 min |

**At scale.** When several teams, several models or several servers are involved.

| Page | What you will understand | Reading time |
|---|---|---|
| [An AI gateway for many teams](ai-gateway.md) | Keys per team, quotas in tokens, budgets, logs, and OpenStack projects. | 10 min |
| [The cost of a token](cost-of-a-token.md) | Yearly cost, measured throughput and utilisation, with a worked example. | 10 min |
| [Kubernetes for AI](kubernetes-for-ai.md) | Two schedulers for one GPU, the GPU Operator, GPU node groups. | 10 min |
| [GPUs in Kubernetes with DRA](gpus-in-kubernetes-with-dra.md) | What DRA changes, the NVIDIA DRA driver, and Nova underneath. | 10 min |
| [Distributed inference](distributed-inference.md) | Routing by KV cache, prefill and decode split, expert parallelism, llm-d. | 12 min |
| [Train across servers](train-across-servers.md) | Why the network decides, SR-IOV, bare metal with Ironic, NCCL settings. | 10 min |
| [Recap of step 4](recap.md) | The island's assistant from the council's request to a cost per token. | 10 min |

**Previous step:** [3. GPUs in OpenStack](../gpus/index.md). **Next step:** [5. AI for operators](../operators/index.md).
