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

| Page | What you will understand | Reading time |
|---|---|---|
| [Why GPUs](why-gpus.md) | Parallel cores, HBM, tensor cores, and how to read a data sheet. | 10 min |
| [Three GPU generations side by side](gpu-generations.md) | H100, Blackwell Ultra, MI355X and Rubin with one grid; power and cooling. | 10 min |
| [How much memory a model needs](memory-a-model-needs.md) | Weights, KV cache, overhead, quantization, training memory, with worked examples. | 15 min |
| [Linking GPUs](linking-gpus.md) | Splitting a model, PCIe and NVLink, RDMA networks, and when they matter. | 10 min |
| [Sharing a GPU](sharing-a-gpu.md) | Passthrough, time-sliced vGPU, MIG and MIG-backed vGPU compared. | 12 min |
| [The software stack](software-stack.md) | Drivers, CUDA, containers, frameworks, and who installs what. | 8 min |

**Previous step:** [1. Understand AI](../understand/index.md). **Next step:** [3. GPUs in OpenStack](../gpus/index.md).
