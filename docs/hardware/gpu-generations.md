---
title: "Four GPUs, three generations"
description: "NVIDIA H100, Blackwell Ultra and Rubin, and AMD Instinct MI355X, read with the same grid: memory, bandwidth, low precision, power. What each generation changes for a private cloud."
tags: [gpu, hardware, hbm, fp4, power]
---

# Four GPUs, three generations

> [!NOTE]
> **In one minute**
>
> - From the H100 (2022) to Rubin (2026), the memory of one data-centre GPU went from **80 GB to 288 GB**, and its
>   bandwidth from **3.35 to 22 TB/s**.
> - New generations add **4-bit formats** (FP4) in hardware: a model takes half the memory of 8 bits, if its quality
>   holds.
> - Power per GPU has doubled: **racks, power and cooling** become part of the GPU project.

**Before you start.** [Why GPUs](why-gpus.md#reading-a-data-sheet). The figures are marked [DOC] and are what the
vendors publish, not measurements.

## The same grid for four GPUs

| Line of the data sheet | NVIDIA H100 SXM | NVIDIA Blackwell Ultra | AMD Instinct MI355X | NVIDIA Rubin |
|---|---|---|---|---|
| GPU memory | 80 GB | 288 GB HBM3e | 288 GB HBM3E | 288 GB HBM4 |
| Memory bandwidth | 3.35 TB/s | 8 TB/s | 8 TB/s | 22 TB/s |
| Power | Up to 700 W | Up to 1,400 W | 1,400 W (typical board power) | [NOT AVAILABLE: not on the page read] |
| Lowest precision in hardware | 8 bits (FP8) | 4 bits (NVFP4) | 4 bits (MXFP4) | [NOT AVAILABLE: not on the page read] |

Sources: [DOC: [NVIDIA H100](https://www.nvidia.com/en-us/data-center/h100/)],
[DOC: [Inside NVIDIA Blackwell Ultra](https://developer.nvidia.com/blog/inside-nvidia-blackwell-ultra-the-chip-powering-the-ai-factory-era)],
[DOC: [AMD Instinct MI355X](https://www.amd.com/en/products/accelerators/instinct/mi350/mi355x.html)],
[DOC: [NVIDIA HGX platform](https://www.nvidia.com/en-us/data-center/hgx/)] for Rubin. Blackwell Ultra is the GPU of
the HGX B300 and DGX B300 systems. Always check the data sheet of the exact product you buy: the same GPU comes in
several variants.

```mermaid
xychart-beta
    title "Memory bandwidth of one GPU (TB/s)"
    x-axis ["H100 SXM", "Blackwell Ultra", "MI355X", "Rubin"]
    y-axis "TB/s" 0 --> 24
    bar [3.35, 8, 8, 22]
```

## What each change means for you

- **More memory per GPU.** A dense 70B model in BF16 (140 GB) needed two H100; it fits on one Blackwell Ultra or
  MI355X with about 150 GB left for the KV cache. Fewer GPUs per replica means fewer links to cross and simpler
  scheduling in Nova (one GPU per instance instead of two on the same host).
- **More bandwidth.** Decode speed follows bandwidth: for the same model, Rubin's 22 TB/s gives an upper limit about
  six and a half times that of an H100 ([How a large language model answers](../understand/how-an-llm-answers.md#worked-example-why-bandwidth-sets-the-speed)).
- **4-bit in hardware.** The weights of a model take half the memory of 8 bits. Quality loss depends on the model and
  the format; models published with 4-bit weights, such as gpt-oss with MXFP4 experts
  ([Mixture of experts](../understand/mixture-of-experts.md)), were trained or tuned for it.
- **Power and cooling.** A DGX B300, eight Blackwell Ultra GPUs, is given at about 14 kW
  [DOC: [NVIDIA DGX B300](https://www.nvidia.com/en-us/data-center/dgx-b300)]. Many existing racks cannot supply or cool
  that; check with the data centre before the purchase, not after.

## Worked example: one server for a large MoE model

A mixture-of-experts model of 1.6 trillion parameters in 8 bits needs about 1,600 GB for its weights.

1. **H100 servers (8 × 80 GB = 640 GB):** three servers for the weights alone, linked by a fast network.
2. **HGX B300 server (2.1 TB of GPU memory in total**
   [DOC: [NVIDIA HGX platform](https://www.nvidia.com/en-us/data-center/hgx/)]**):** the weights fit in one server, with
   about 500 GB left for the KV cache.

The 2.1 TB is the figure of the page read. Eight GPUs of 288 GB would make 2.3 TB: this page keeps the lower,
published figure, and the conclusion is the same with either.

One server instead of three removes the network between servers from serving. That simplification, more than raw
speed, is often what a new generation brings to a private cloud.

## What does not change

- **The method.** Memory first, then bandwidth, then measured throughput
  ([Size an inference platform](../run/size-a-platform.md)).
- **OpenStack's view.** Nova gives a GPU to an instance by passthrough or as a vGPU, whatever its generation. What must
  be checked for each new GPU is support in the driver, the vGPU software and the hypervisor stack, in their release
  notes ([GPUs in OpenStack](../gpus/index.md)).
- **Older GPUs stay useful.** An H100 or an L40S serves small and medium models well. A platform often mixes
  generations, with flavors and traits that keep each model on the right GPUs ([Scheduling](../gpus/scheduling.md)).

## Common mistakes

- **Comparing compute figures across generations.** They are often given at different precisions or with sparsity.
  Compare memory and bandwidth first, and compute at the same precision.
- **Buying for 4-bit without testing.** The memory gain is real; the quality must be measured on your tasks.
- **Forgetting the room.** A server of 14 kW needs a rack, power feeds and cooling that many rooms do not have.

## Check yourself

??? question "A dense 70B model in BF16: how many H100 and how many Blackwell Ultra GPUs to hold the weights?"

    About 140 GB: two H100 (80 GB each), or one Blackwell Ultra (288 GB), with room left for the KV cache.

??? question "Which line of the data sheet sets the decode speed for one user?"

    Memory bandwidth.

??? question "Why can a newer generation simplify a private cloud even at the same price per token?"

    A large model fits in fewer GPUs or one server: fewer links to cross, simpler scheduling, no network between servers
    for serving.

## Go further

- The data sheets linked in the table.
- Next page: [How much memory a model needs](memory-a-model-needs.md).
