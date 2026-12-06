---
title: "Scheduling and capacity"
description: "How Nova and Placement place a GPU instance: resource classes, traits, NUMA and filters; why a host with a free GPU can refuse an instance; how to keep GPU hosts for GPU instances and read the remaining capacity."
tags: [gpu, nova, placement, scheduling, traits, aggregates, capacity]
---

# Scheduling and capacity

> [!NOTE]
> **In one minute**
>
> - A GPU instance is placed in two passes: **Placement** finds hosts with the right resources and traits, then the
>   **scheduler filters** check what Placement does not know (PCI details, NUMA).
> - A host can show a free GPU and still refuse an instance: wrong type, wrong NUMA node, or a filter missing.
> - GPU hosts are expensive. Make sure **ordinary instances cannot fill them**, with an isolated aggregate.

**Before you start.** [PCI passthrough in Nova](pci-passthrough.md) and [Virtual GPUs in Nova](vgpu.md).
Version read: Nova `33.0.2` ([Sources](../reference/sources.md)).

## Two passes

```mermaid
flowchart TB
    F["Flavor<br/>VCPU 16, RAM 128 GB,<br/>resources:VGPU=1,<br/>trait:CUSTOM_L40S=required"] --> P
    P["Placement<br/>which providers have the resources,<br/>in a tree with the trait?"] -->|"allocation candidates"| FI
    FI["Scheduler filters<br/>compute up? image fits?<br/>PCI device free, right NUMA node?"] -->|"hosts that pass"| W
    W["Weighers sort the hosts"] --> C["First host claimed:<br/>allocation written in Placement"]
    P -.->|"empty list"| NV["NoValidHost"]
    FI -.->|"no host passes"| NV
```

What Placement knows: resource classes (`VGPU`, `CUSTOM_PCI_10DE_20B5`, your `CUSTOM_` classes), inventories, traits
and aggregates. What only the filters know: the details of each PCI device when it is not tracked in Placement, and
NUMA topology. That is why `PciPassthroughFilter` matters for passthrough, even with tracking in Placement, which
extends the filter and does not replace it [CODE 1].

??? abstract "Sources of this section"

    - **[CODE 1]** `nova/nova/conf/scheduler.py:907-921`

## Ask Placement yourself

The question the scheduler asks can be asked by hand, read-only, with the `osc-placement` plugin:

```console
# Which providers could give one vGPU right now?
openstack allocation candidate list --resource VGPU=1

# Same, for a passthrough class and a trait
openstack allocation candidate list --resource CUSTOM_PCI_10DE_20B5=1 --required CUSTOM_GPU_A100

# Usage of one GPU provider
openstack resource provider usage show <provider uuid>
```

An empty list means no host can take the request, before any filter is involved.

## Why a "free" host refuses an instance

| Symptom | Likely cause | Where to look |
|---|---|---|
| vGPU free on the host, NoValidHost | The free GPU holds **another vGPU type**; a GPU serves one type at a time. | [Virtual GPUs in Nova](vgpu.md), `mdev_supported_types/*/available_instances` |
| GPU free, NoValidHost with `required` NUMA policy | The free GPU is on a NUMA node whose CPUs or memory are used up. | `hw:pci_numa_affinity_policy`, [PCI passthrough](pci-passthrough.md#numa-affinity) |
| Boot reaches the host, then fails | `PciPassthroughFilter` missing: the scheduler did not check the device. | `[filter_scheduler] enabled_filters` |
| Two vGPUs asked, NoValidHost | Both asked in one request group: they must come from different GPUs. | Request groups `resources1:` and `resources2:` |
| Flavor with a trait, NoValidHost | Trait not set on the right provider (the GPU child, not the host). | `openstack resource provider trait list <uuid>` |

## Keep GPU hosts for GPU instances

Without a rule, the scheduler happily puts a small web server on a host full of GPUs; the GPUs then wait for CPU and
memory that are gone. Nova offers an **isolated aggregate**: with
`[scheduler] enable_isolated_aggregate_filtering = true`, an aggregate whose metadata says
`trait:CUSTOM_GPU_HOST=required` only accepts instances whose flavor or image also require that trait
[CODE 2].

```console
openstack aggregate create gpu-hosts
openstack aggregate add host gpu-hosts compute-07
openstack --os-placement-api-version 1.6 trait create CUSTOM_GPU_HOST
# add CUSTOM_GPU_HOST to the root provider of compute-07, keeping its existing traits
openstack aggregate set --property trait:CUSTOM_GPU_HOST=required gpu-hosts
openstack flavor set gpu.a100.1 --property trait:CUSTOM_GPU_HOST=required
```

The trait set on the host's provider must be added to the traits it already has: the command replaces the list
[CODE 3].

??? abstract "Sources of this section"

    - **[CODE 2]** `nova/nova/conf/scheduler.py:168-184`, `nova/doc/source/reference/isolate-aggregates.rst:48-93`
    - **[CODE 3]** `nova/doc/source/reference/isolate-aggregates.rst:63-75`

## Reading capacity

GPU capacity is counted in **devices**, not in percent. Three numbers per GPU model are enough to start:

- **Total**: the inventory of the GPU class, summed over providers.
- **Used**: allocations against it.
- **Placeable**: how many more instances of each GPU flavor fit, which is less than total minus used when vGPU types
  or NUMA constrain the free devices. `openstack allocation candidate list` with the flavor's resources answers it.

> [!NOTE]
> **What changes in 2026.2.** With unified limits, the quota check now counts GPU resources requested through PCI
> aliases and through `resources:` extra specs, so a project can get a quota on GPUs
> [DOC: [Nova 2026.2 release notes](https://docs.openstack.org/releasenotes/nova/2026.2.html)].

## Worked example: two vGPU types, one cloud

Two hosts with L40S cut in 12 GB vGPUs, one host with H100 cut in 20 GB vGPUs.

1. Each host enables its type with its own class: `mdev_class = CUSTOM_VGPU_L40S_12G` on the first two,
   `CUSTOM_VGPU_H100_20G` on the third.
2. Flavors: `vgpu.l40s.12g` with `resources:CUSTOM_VGPU_L40S_12G=1`, `vgpu.h100.20g` with
   `resources:CUSTOM_VGPU_H100_20G=1`.
3. All three hosts in the `gpu-hosts` aggregate; both flavors require `CUSTOM_GPU_HOST`.
4. Check: `openstack allocation candidate list --resource CUSTOM_VGPU_H100_20G=1` lists only the third host.

The class names are choices of yours.

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. Running it on hardware has not been done by the maintainers.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Common mistakes

- **Setting a vGPU trait on the compute node's root provider.** vGPU inventories sit on the GPU child providers; put
  type traits there, and the "GPU host" isolation trait on the root.
- **Replacing a provider's traits instead of adding one.** `resource provider trait set` sets the whole list.
- **Reading "GPU free" from `nvidia-smi`.** Nova schedules from Placement and its own records, not from the driver.

## Check yourself

??? question "Placement returns candidates but the boot still fails with NoValidHost. Where do you look next?"

    At the scheduler filters: PCI devices and NUMA are checked there, after Placement.

??? question "How do you stop ordinary flavors from landing on GPU hosts?"

    Put the GPU hosts in an aggregate with `trait:<TRAIT>=required`, give the hosts that trait, require it in the GPU
    flavors, and enable `enable_isolated_aggregate_filtering`.

??? question "Why can 'total minus used' overstate the room left?"

    Free devices may hold another vGPU type or sit on a NUMA node that cannot host the instance.

## Go further

- Nova: [Filtering hosts by isolating aggregates](https://docs.openstack.org/nova/latest/reference/isolate-aggregates.html).
- Next page: [Configure with Kolla-Ansible](configure-with-kolla.md).
