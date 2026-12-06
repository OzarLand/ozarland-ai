---
title: "2. The hardware"
description: "Step 2 of OzarLand AI: why AI runs on GPUs, how much GPU memory a model needs, how GPUs are linked, the ways to share one GPU, and the software stack."
tags: [gpu, hardware, learning-path]
---

# 2. The hardware

<figure class="oz-scene"><img src="../assets/images/scenes/workshop-banner.webp" width="1400" height="350" alt="A workshop terrace with brass cabinets, gauges and tools, open on the sea."><figcaption>The workshop: brass machines and their cabinets, where the hardware is explained.</figcaption></figure>

Most questions about hosting AI come down to two numbers: how much GPU memory a model needs, and how fast data moves to
and between GPUs. This step teaches how to work them out, then how a GPU is shared and what software runs on it.

> [!NOTE]
> **In one minute**
>
> - GPU memory decides whether a model fits; memory bandwidth decides how fast it answers.
> - Serving needs memory for the weights and for the KV cache of every request in flight.
> - A GPU is given whole (passthrough), shared in turns (vGPU) or cut in isolated slices (MIG).

**Where this step sits.** A question goes down these five layers; this step is the highlighted one
([the whole picture](../index.md#the-whole-picture)).

```mermaid
flowchart LR
    S5["5. Assistants<br/>for operators"] --> S4["4. The service<br/>that answers"] --> S1["1. The model"] --> S3["3. OpenStack<br/>gives the GPU"] --> S2["2. The GPU"]
    classDef here fill:#f3e3c3,stroke:#6b4220,stroke-width:3px,color:#152a50
    class S2 here
```

| Page | What you will understand | Reading time |
|---|---|---|
| [Why GPUs](why-gpus.md) | Parallel cores, HBM, tensor cores, and how to read a data sheet. | 10 min |
| [Four GPUs, three generations](gpu-generations.md) | H100, Blackwell Ultra, MI355X and Rubin with one grid; power and cooling. | 10 min |
| [How much memory a model needs](memory-a-model-needs.md) | Weights, KV cache, overhead, quantization, training memory, with worked examples. | 15 min |
| [Linking GPUs](linking-gpus.md) | Splitting a model, PCIe and NVLink, RDMA networks, and when they matter. | 10 min |
| [Sharing a GPU](sharing-a-gpu.md) | Passthrough, time-sliced vGPU, MIG and MIG-backed vGPU compared. | 12 min |
| [The software stack](software-stack.md) | Drivers, CUDA, containers, frameworks, and who installs what. | 8 min |
| [Recap of step 2](recap.md) | What you can do now, five things to remember, and an exercise on the island's assistant. | 8 min |

**Previous step:** [1. Understand AI](../understand/index.md). **Next step:** [3. GPUs in OpenStack](../gpus/index.md).
