---
title: "3. GPUs in OpenStack"
description: "Step 3 of OzarLand AI: how a GPU reaches an instance through Nova, PCI passthrough, virtual GPUs, scheduling, Kolla-Ansible configuration, migration and maintenance, choosing, and Cyborg."
tags: [gpu, nova, placement, kolla-ansible, vgpu, pci-passthrough, learning-path]
---

# 3. GPUs in OpenStack

<figure class="oz-scene"><img src="../assets/images/scenes/citadel-banner.webp" width="1400" height="350" alt="A white citadel with banners and waterfalls on a hill above the sea."><figcaption>The citadel above the harbour: the cloud that hands out the GPUs.</figcaption></figure>

This step is for the people who run the cloud. It explains how Nova gives a GPU to an instance, how to configure it
with Kolla-Ansible, and what it changes for scheduling and maintenance. It reads OpenStack 2026.1 (Nova 33.0.2,
Kolla-Ansible 22.2.0), with boxes on what changes in 2026.2 ([Sources](../reference/sources.md)).

> [!NOTE]
> **In one minute**
>
> - Nova has two mechanisms: **PCI passthrough** (a whole GPU, or a vGPU delivered as a virtual function) and
>   **mediated devices** (vGPUs that Nova creates).
> - Placement counts the GPUs; flavors ask for them; traits and aggregates keep GPU hosts for GPU instances.
> - Cold operations work; **live migration** has conditions. Plan maintenance around free GPUs of the same kind.

**Where this step sits.** A question goes down these five layers; this step is the highlighted one
([the whole picture](../index.md#the-whole-picture)).

```mermaid
flowchart LR
    S5["5. Assistants<br/>for operators"] --> S4["4. The service<br/>that answers"] --> S1["1. The model"] --> S3["3. OpenStack<br/>gives the GPU"] --> S2["2. The GPU"]
    classDef here fill:#f3e3c3,stroke:#6b4220,stroke-width:3px,color:#152a50
    class S3 here
```

| Page | What you will understand | Reading time |
|---|---|---|
| [How a GPU reaches a guest](four-ways.md) | The two Nova mechanisms and the four ways, and how to tell which one a host uses. | 8 min |
| [PCI passthrough in Nova](pci-passthrough.md) | IOMMU, device specifications, aliases, flavors, NUMA, tracking in Placement, one-time-use devices. | 15 min |
| [Virtual GPUs in Nova](vgpu.md) | vGPU types, one provider per physical GPU, several types, SR-IOV GPUs, limits. | 15 min |
| [Scheduling and capacity](scheduling.md) | Placement and filters, why a "free" host refuses, isolated aggregates, reading capacity. | 12 min |
| [Configure with Kolla-Ansible](configure-with-kolla.md) | Host versus containers, override files, GPU hosts only, the missing filter, the SR-IOV trap. | 15 min |
| [Lifecycle of a GPU instance](lifecycle.md) | Live and cold migration, resize, evacuation, suspend, and draining a GPU host. | 12 min |
| [Choose for the context](choosing.md) | A decision path and three scenarios. | 8 min |
| [Cyborg or Nova alone](cyborg.md) | What Cyborg adds, what it blocks in 2026.1, what 2026.2 changes. | 10 min |
| [Recap of step 3](recap.md) | What you can do now, five things to remember, and an exercise on the island's GPU hosts. | 8 min |

Nothing here was run by the maintainers on GPU hardware: pages say so where a test is needed, and feedback from the
community is welcome ([How to learn](../start/how-to-learn.md#what-this-site-does-not-do)).

**Previous step:** [2. The hardware](../hardware/index.md). **Next step:** [4. Run AI on OpenStack](../run/index.md).
