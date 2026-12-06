---
title: "Choose for the context"
description: "A decision path for GPUs in OpenStack: whole GPU, vGPU or MIG-backed vGPU; migrate or not; one or several GPU models; with three scenarios."
tags: [gpu, decision, pci-passthrough, vgpu, mig, design]
---

# Choose for the context

> [!NOTE]
> **In one minute**
>
> - Three questions decide most designs: **does one workload need a whole GPU, must instances move while running,
>   and can you pay a vGPU licence?**
> - Big models and training take **whole GPUs** by passthrough. Many small users share **vGPUs**; MIG-backed vGPUs
>   when they need isolation of memory and performance.
> - Write the choice down per GPU model and per host group, with what it gives up.

**Before you start.** All the previous pages of this step, and [Sharing a GPU](../hardware/sharing-a-gpu.md).

## The decision path

```mermaid
flowchart TB
    Q1{"Does one instance need<br/>a whole GPU or more?"}
    Q1 -->|yes| PT["Whole GPU by PCI passthrough<br/>training, large models"]
    Q1 -->|no| Q2{"Is a vGPU licence possible?"}
    Q2 -->|no| SV["Whole GPUs shared by one serving platform<br/>or smaller cards"]
    Q2 -->|yes| Q3{"Must users be isolated<br/>from each other's load?"}
    Q3 -->|yes| MIG["MIG-backed vGPU"]
    Q3 -->|no| TS["Time-sliced vGPU"]
    MIG --> Q4{"Must instances move<br/>while running?"}
    TS --> Q4
    Q4 -->|yes| LM["vGPU as mediated device,<br/>with the libvirt, QEMU, kernel minimums<br/>and the vendor's support"]
    Q4 -->|no| PR["Planned restarts for maintenance"]
%% narrow:
%% flowchart TB
%%     Q1(["Does one instance<br/>need a whole<br/>GPU or more?"])
%%     Q1 -->|yes| PT["Whole GPU by<br/>PCI passthrough<br/>training,<br/>large models"]
%%     Q1 -->|no| Q2(["Is a vGPU<br/>licence<br/>possible?"])
%%     Q2 -->|no| SV["Whole GPUs<br/>shared by one<br/>serving platform<br/>or smaller cards"]
%%     Q2 -->|yes| Q3(["Must users be<br/>isolated from<br/>each other's<br/>load?"])
%%     Q3 -->|yes| MIG["MIG-backed<br/>vGPU"]
%%     Q3 -->|no| TS["Time-sliced<br/>vGPU"]
%%     MIG --> Q4(["Must instances<br/>move while<br/>running?"])
%%     TS --> Q4
%%     Q4 -->|yes| LM["vGPU as mediated<br/>device, with the<br/>libvirt, QEMU,<br/>kernel minimums<br/>and the vendor's<br/>support"]
%%     Q4 -->|no| PR["Planned<br/>restarts for<br/>maintenance"]
```

## What each choice gives up

| Choice | Gives | Gives up |
|---|---|---|
| Whole GPU, passthrough | Full performance, no vGPU licence, simple host | No sharing; no live migration in practice; a free GPU waits idle |
| Time-sliced vGPU | Many users per GPU; live migration possible | Licence; users share compute time; one type per GPU |
| MIG-backed vGPU | Isolation of memory and compute slices | Licence; fixed slice sizes; fewer slices than time-sliced users |
| Several GPU models in one cloud | Right size per workload | One class or trait per model, more flavors, more spare capacity to keep |

## Three scenarios

**A research lab training models.** Few users, long jobs, big memory. Whole H100s by passthrough, flavors with 1, 2,
4 and 8 GPUs, `required` NUMA policy for the 1- and 2-GPU flavors. Maintenance by checkpoint and restart. No vGPU
licence.

**An internal inference platform.** One team runs a serving platform for the whole company (step 4). Whole GPUs by
passthrough to a few large instances, or to Kubernetes worker nodes; users never get a GPU instance of their own. The
sharing happens in the serving software, not in the hypervisor.

**A teaching cloud.** Many students, small models, notebooks. vGPUs of 8 to 12 GB, licence budgeted; MIG-backed if
one student's job must not slow the others. Isolated aggregate for the GPU hosts, quotas per class
(2026.2 with unified limits), and live migration if the vendor supports it on the chosen GPU.

## Write the decision down

For each GPU host group, one short record:

- GPU model, count per host, way (passthrough, vGPU type, MIG profile).
- Flavors, classes and traits; aggregate.
- Maintenance method (live migration, cold migration, checkpoint).
- Spare capacity kept (how many free GPUs of each kind, and why).
- What would make you change (new GPU model, licence change, OpenStack 2026.2).

The OzarLand skill `openstack-operational-decisions` helps structure such a choice
([Skills](https://academy.ozarland.com/skills/)).

## Common mistakes

- **Choosing vGPU for training jobs.** They want the whole card and its memory; vGPU adds a licence and a scheduler
  between them and it.
- **Giving every team its own GPU instance for inference.** One serving platform often uses the same GPUs far better.
- **Forgetting spare capacity.** Without free GPUs of the same kind, maintenance stops.

## Check yourself

??? question "A team needs 70 GB of GPU memory for one model. Which way?"

    A whole GPU by passthrough (80 GB or more), or several whole GPUs.

??? question "When is MIG-backed vGPU better than time-sliced vGPU?"

    When users need isolation: one user's job must not take memory bandwidth or compute time from the others.

??? question "Why can one serving platform beat a GPU instance per team?"

    The serving software batches requests from all teams on the same GPUs, which stay busy instead of idle.

## Go further

- Next page: [Cyborg or Nova alone](cyborg.md).
