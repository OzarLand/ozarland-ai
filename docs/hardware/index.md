---
title: "2. The hardware"
description: "Step 2 of OzarLand AI, being written: why AI runs on GPUs, how much GPU memory a model needs, how GPUs are linked, and the ways to share one GPU."
tags: [gpu, hardware, learning-path]
---

# 2. The hardware

> [!NOTE]
> **Being written.** This page says what the step will hold.

**In one minute.** Most questions about hosting AI come down to two numbers: how much GPU memory a model needs, and how
fast data moves to and between GPUs. This step teaches how to work them out.

## What this step will hold

| Page | What you will understand |
|---|---|
| Why GPUs | Parallel cores, high-bandwidth memory, tensor cores: why a GPU and not more CPUs. |
| How much memory a model needs | Parameters times bytes per parameter, quantization, the cache that grows with the context, with worked examples. |
| Linking GPUs | Inside a server (PCIe, NVLink) and between servers (InfiniBand, RoCE), and when it matters. |
| Sharing a GPU | Passthrough, vGPU, MIG and time-slicing compared on one page. |
| The software stack | Host driver, CUDA, container toolkit, and what needs a vendor licence. |

**Previous step:** [1. Understand AI](../understand/index.md). **Next step:** [3. GPUs in OpenStack](../gpus/index.md).
