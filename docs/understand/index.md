---
title: "1. Understand AI"
description: "Step 1 of OzarLand AI: what a model is, how a large language model answers, and the four uses of AI with what each asks of the infrastructure."
tags: [ai, llm, learning-path]
---

# 1. Understand AI

<figure class="oz-scene"><img src="../assets/images/scenes/library-banner.webp" width="1400" height="350" alt="A white library with a domed observatory and a telescope on a terrace above the sea."><figcaption>The library of the island, with its observatory: where the first ideas of AI are read.</figcaption></figure>

Before hosting AI, it helps to know what it is made of. This step explains it for someone who knows servers but not
machine learning: no mathematics beyond multiplication, one idea per page.

> [!NOTE]
> **In one minute**
>
> - A model is a large set of numbers learned from data; serving it means keeping those numbers in fast memory.
> - A language model writes one token at a time and reads its weights for each one; one GPU serves many users by
>   writing their tokens in the same pass.
> - Training, fine-tuning, RAG and agents are four different jobs, with four different infrastructures.

**Where this step sits.** A question goes down these five layers; this step is the highlighted one
([the whole picture](../index.md#the-whole-picture)).

```mermaid
flowchart LR
    S5["5. Assistants<br/>for operators"] --> S4["4. The service<br/>that answers"] --> S1["1. The model"] --> S3["3. OpenStack<br/>gives the GPU"] --> S2["2. The GPU"]
    classDef here fill:#f3e3c3,stroke:#6b4220,stroke-width:3px,color:#152a50
    class S1 here
```

| Page | What you will understand | Reading time |
|---|---|---|
| [What a model is](what-is-a-model.md) | Parameters and weights, training versus inference, the size of a model. | 10 min |
| [How a large language model answers](how-an-llm-answers.md) | Tokens, prefill and decode, memory bandwidth, attention and the KV cache. | 12 min |
| [From one user to many](from-one-user-to-many.md) | Batching, throughput, the memory each request takes, the settings of a request. | 8 min |
| [Four uses, four infrastructures](four-uses.md) | Training, fine-tuning, RAG and agents, and what each needs. | 12 min |
| [Mixture of experts](mixture-of-experts.md) | Going deeper: total and active parameters, memory, speed, and when the network matters. | 10 min |
| [Models that think](models-that-think.md) | Going deeper: thinking tokens, what they cost, when to turn them off. | 8 min |
| [Open weights and licences](open-weights-and-licences.md) | Open weights, open source AI, and what to check in a model licence. | 8 min |
| [Recap of step 1](recap.md) | What you can do now, five things to remember, and an exercise on the island's assistant. | 8 min |

**Next step:** [2. The hardware](../hardware/index.md).
