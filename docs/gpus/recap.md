---
title: "Recap of step 3: what you know about GPUs in OpenStack"
description: "Recap of step 3 of OzarLand AI: what you can do now, five things to remember about GPUs in Nova and Kolla-Ansible, and an exercise on the island's GPU hosts."
tags: [openstack, nova, gpu, recap, learning-path]
---

# Recap of step 3: what you know about GPUs in OpenStack

> [!NOTE]
> **In one minute**
>
> - Step 3 showed how Nova gives a GPU to an instance: **PCI passthrough** or **mediated devices**, counted in **Placement**, asked for by a **flavor**.
> - With Kolla-Ansible it is plain Nova configuration in **override files**; the drivers stay on the host.
> - The exercise below prepares the island's GPU hosts and plans their first maintenance.

**Before you start.** The pages of [step 3](index.md). It reads OpenStack 2026.1, like the whole step. This page is a summary: the explanations and the evidence are on the pages it
links to.

## What you can do now

- Tell which of the two Nova mechanisms a GPU host uses.
- Write the three pieces of a PCI passthrough setup: device specification, alias, flavor.
- Explain why a host with a free GPU can still refuse an instance.
- Place the GPU settings in the right Kolla-Ansible override files, for the GPU hosts only.
- Plan the maintenance of a GPU host, knowing what can and cannot move while running.
- Choose between whole GPUs and vGPUs for a workload, and write the choice down.

## Five things to remember

| # | To remember | Where it is explained |
|---|---|---|
| 1 | **Two mechanisms:** PCI passthrough (`[pci]`) and mediated devices (`[devices]`). Know which one each host uses | [How a GPU reaches a guest](four-ways.md) |
| 2 | **Three pieces for passthrough:** the device specification on the compute node, the alias, the flavor that asks for it | [PCI passthrough in Nova](pci-passthrough.md) |
| 3 | **One physical GPU serves one vGPU type at a time.** Plan the types per host before filling it | [Virtual GPUs in Nova](vgpu.md) |
| 4 | **Kolla-Ansible 22.2.0 has no GPU switch, and does not add `PciPassthroughFilter`.** Both go in override files | [Configure with Kolla-Ansible](configure-with-kolla.md) |
| 5 | **Maintenance of a GPU host is mostly a planned stop and restart,** and it needs free GPUs of the same kind elsewhere | [Lifecycle of a GPU instance](lifecycle.md) |

## Bring it together: the island's case

The island has four GPU hosts, each with four A100 of 80 GB: 16 GPUs. The assistant needs three instances with one
whole GPU each ([the island's case](../start/the-island-case.md)). Kest prepares the hosts, Jo writes the configuration.

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. The answers below follow the pages of this step, which are
> written from the source code and the documentation. Nobody ran them on GPU hardware.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Check yourself

??? question "Which mechanism does the island use, and which pieces of configuration does Jo write?"

    PCI passthrough: one whole GPU per instance. Jo writes a **device specification** on the GPU hosts (which
    devices may be handed out), an **alias** `a100` that names them, and a **flavor** that asks for one
    (`pci_passthrough:alias=a100:1`). With Kolla-Ansible these go in override files, inside a condition on the
    group of GPU hosts, and Jo adds `PciPassthroughFilter` to the scheduler's filters, because Kolla-Ansible does
    not ([Configure with Kolla-Ansible](configure-with-kolla.md#worked-example-one-rack-of-a100-hosts)).

??? question "An ordinary instance without a GPU lands on a GPU host and fills its memory. What was forgotten?"

    The isolated aggregate. GPU hosts must be kept for GPU instances, or ordinary instances fill their CPU and
    memory and the free GPUs become unusable
    ([Scheduling and capacity](scheduling.md#keep-gpu-hosts-for-gpu-instances)).

??? question "Kest must empty one GPU host for a firmware update. It runs one of the three instances of the assistant. What is the plan?"

    Live migration is refused for a passed-through GPU, so the instance stops and restarts: a cold migration, in a
    window agreed with the people of the watch. The destination needs one free A100. During the move the two other
    instances carry the load: this is why the sizing of step 4 adds a spare copy and spreads the copies over at
    least two hosts ([Lifecycle of a GPU instance](lifecycle.md)).

## Go further

- Next step: [4. Run AI on OpenStack](../run/index.md).
- [The island's case](../start/the-island-case.md): the figures and the people.
