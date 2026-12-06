---
title: "Sharing a GPU"
description: "Passthrough, time-sliced vGPU, MIG and MIG-backed vGPU, and time-slicing in containers: how each one shares (or not) a GPU, with isolation, performance and flexibility compared."
tags: [gpu, passthrough, vgpu, mig, time-slicing]
---

# Sharing a GPU

> [!NOTE]
> **In one minute**
>
> - **Passthrough** gives a whole GPU to one VM: full speed, no sharing.
> - **vGPU** lets several VMs share one GPU through the vendor's software, taking turns (**time-sliced**) or each on its
>   own slice of the chip (**MIG-backed**).
> - **MIG** cuts one GPU into isolated instances with their own memory and cores.
> - Choose by what you need most: performance, isolation, or many small users.

**Before you start.** [Why GPUs](why-gpus.md). The vendor statements are marked [DOC]; the rest is background.

## Four ways, side by side

| Way | What a VM gets | Shared? | Isolation | Notes |
|---|---|---|---|---|
| **Passthrough** | The whole physical GPU | No | Complete | Simplest; the guest uses the normal driver |
| **Time-sliced vGPU** | A virtual GPU with a fixed share of the memory; compute shared in turns | Yes | Memory separated; compute shared, so a busy neighbour slows you | Needs the vendor's host software and a licence |
| **MIG** | A GPU instance: its own memory and cores | Yes | Hardware-separated | On MIG-capable data-centre GPUs; used inside a VM through MIG-backed vGPU |
| **MIG-backed vGPU** | A virtual GPU on one MIG instance | Yes | Hardware-separated | Combines vGPU management with MIG isolation |

There is also **time-slicing in containers**: several containers share one GPU that is already inside a server or a VM,
with no isolation at all. It is a Kubernetes setting, not a way to give a GPU to VMs ([step 4](../run/index.md)).

```mermaid
flowchart LR
    subgraph M["MIG-backed vGPU"]
        MG["Physical GPU"] --> MI1["MIG instance"] & MI2["MIG instance"]
        MI1 --> MV1["VM 1"]
        MI2 --> MV2["VM 2"]
    end
    subgraph T["Time-sliced vGPU"]
        TG["Physical GPU<br/>memory split, cores in turns"] --> TV1["VM 1"] & TV2["VM 2"] & TV3["VM 3"]
    end
    subgraph P["Passthrough"]
        PG["Physical GPU"] --> PV["VM 1"]
    end
%% narrow:
%% flowchart TB
%%     subgraph P["Passthrough"]
%%         direction LR
%%         PG["Physical<br/>GPU"] --> PV["VM 1"]
%%     end
%%     subgraph T["Time-sliced vGPU"]
%%         direction LR
%%         TG["Physical GPU<br/>memory split,<br/>cores in turns"] --> TV["VM 1, VM 2,<br/>VM 3"]
%%     end
%%     subgraph M["MIG-backed vGPU"]
%%         direction LR
%%         MG["Physical GPU<br/>cut into two<br/>MIG instances"] --> MV["VM 1, VM 2<br/>one instance each"]
%%     end
%%     P ~~~ T ~~~ M
```

## Passthrough

The hypervisor hands the physical device to the VM through the IOMMU (the unit that lets a device read and write only
the memory of the VM it belongs to). The guest installs the normal driver and sees a real GPU. Nothing is shared, and
the host cannot use the GPU while the VM has it.

## vGPU

The vendor's software on the host (NVIDIA calls it the Virtual GPU Manager) presents several **virtual GPUs** from one
physical GPU. Each vGPU **type** (or profile) fixes how much GPU memory it gets; the number of vGPUs a GPU can host
follows from it. NVIDIA describes two partitioning modes [DOC: [NVIDIA vGPU for Compute](https://docs.nvidia.com/ai-enterprise/release-8/latest/infra-software/vgpu/overview.html)]:

- **Time-sliced:** the VMs take turns on the GPU's cores.
- **MIG-backed:** each VM owns the cores and engines of its GPU instance and runs in parallel with the others.

NVIDIA's vGPU for compute workloads is licensed through NVIDIA AI Enterprise
[DOC: [NVIDIA vGPU for Compute](https://docs.nvidia.com/ai-enterprise/release-8/latest/infra-software/vgpu/overview.html)],
and a guest that gets no licence within 20 minutes runs with degraded performance
[DOC: [NVIDIA vGPU licensing](https://docs.nvidia.com/vgpu/21.0/grid-licensing-user-guide/intro-to-grid-licensing.html)].
The licence server is a dependency of every vGPU instance.

## MIG

Multi-Instance GPU cuts one GPU into instances, each with its own memory, cache and cores. An H100 SXM can be cut into
up to 7 instances of 10 GB [DOC: [NVIDIA H100](https://www.nvidia.com/en-us/data-center/h100/)]. One instance cannot slow
down another, which makes MIG the strongest way to share a GPU between tenants.

## Choosing

| If you need... | Prefer |
|---|---|
| Full performance, a large model, or several linked GPUs in one VM | Passthrough |
| Many small users (notebooks, small models) and live migration | vGPU |
| Several tenants on one GPU with strict isolation | MIG-backed vGPU |
| Several containers of one team inside one VM | Passthrough or vGPU to the VM, then time-slicing in Kubernetes |

## What each tenant can feel

Sharing is not only a question of memory. What a tenant notices depends on the way:

| Effect | Passthrough | Time-sliced vGPU | MIG-backed vGPU |
|---|---|---|---|
| A neighbour runs a heavy job | Nothing | Slower: the cores are shared in turns | Nothing: cores and memory bandwidth are separate |
| A neighbour's job crashes the GPU | No neighbour | The vendor's software isolates the VMs; check its release notes for your GPU | Contained in its instance |
| Memory available | The whole GPU | The share fixed by the vGPU type | The size of the MIG instance |
| Maintenance of the host | The VM restarts | Live migration possible, under conditions ([Lifecycle](../gpus/lifecycle.md)) | Same as vGPU |

A common pattern follows: whole GPUs for the platforms that serve many users through one service, vGPUs for people
who each need a small GPU of their own (notebooks, experiments, teaching).

## Common mistakes

- **"vGPU gives each VM a fraction of the speed."** A time-sliced vGPU can use the whole GPU when its neighbours are
  idle, and much less when they are busy. Its share of memory, however, is fixed.
- **"MIG and vGPU are competitors."** For VMs, MIG is used *through* vGPU (MIG-backed vGPU).
- **"Passthrough needs no vendor software."** It needs no host software, but the guest still needs the vendor's driver
  and, for some uses, a licence.

## Check yourself

??? question "Two tenants must share one GPU, and one must never slow the other down. Which way?"

    MIG-backed vGPU: each tenant's VM gets a hardware-separated MIG instance.

??? question "What happens to a vGPU guest that cannot reach the licence server?"

    After 20 minutes without a licence, its performance is degraded, according to NVIDIA's licensing guide.

??? question "Is time-slicing in Kubernetes a way to share a GPU between VMs?"

    No. It shares a GPU already given to one server or VM between its containers, with no isolation.

## Go further

- Next page: [The software stack](software-stack.md).
- How OpenStack gives each of these to an instance: [step 3, GPUs in OpenStack](../gpus/index.md).
