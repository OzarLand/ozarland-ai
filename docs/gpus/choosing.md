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

```text
1. Does one instance need the memory of a whole GPU (or several)?
      yes ─► whole GPU by PCI passthrough            (training, large models)
      no  ─► 2.
2. Is a vGPU licence possible (budget, vendor support)?
      no  ─► whole GPU, smaller cards, or more users per instance (one serving platform for many)
      yes ─► 3.
3. Do the users need isolated memory bandwidth and faults (one noisy user must not slow the others)?
      yes ─► MIG-backed vGPU                         (on GPUs with MIG)
      no  ─► time-sliced vGPU
4. Must instances move while running for maintenance?
      yes ─► vGPU as mediated device, with the libvirt/QEMU/kernel minimums, and the vendor's support for your GPU
      no  ─► any of the above, with planned restarts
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
