---
title: "PCI passthrough in Nova"
description: "How Nova hands a whole GPU, or a vGPU virtual function, to an instance: IOMMU on the host, device specifications, aliases, flavors, NUMA affinity, tracking in Placement and one-time-use devices."
tags: [gpu, nova, pci-passthrough, placement, numa, flavor]
---

# PCI passthrough in Nova

> [!NOTE]
> **In one minute**
>
> - PCI passthrough gives a guest **direct control** of a PCI device: a whole GPU, or one virtual function of a GPU.
> - Three pieces of configuration work together: the **device specification** on the compute node says what may be
>   handed out, the **alias** names it, the **flavor** asks for it.
> - Since Zed, Nova can **track the devices in Placement**; once you turn this on for a host, you cannot turn it off.

**Before you start.** [How a GPU reaches a guest](four-ways.md).
Version read: Nova `33.0.2` ([Sources](../reference/sources.md)).

## The chain, in one picture

```mermaid
flowchart TB
    subgraph CN["Compute node"]
        DS["[pci] device_spec<br/>this GPU may be handed out"]
    end
    subgraph CT["Controllers and compute nodes"]
        AL["[pci] alias<br/>a100 = vendor 10de, product 20b5"]
    end
    subgraph US["User"]
        FL["Flavor<br/>pci_passthrough:alias = a100:1"]
    end
    DS -->|"device tracked"| AL
    AL -->|"name requested"| FL
    FL --> IN["Instance with one A100"]
```

Each link fails in its own way. A device not matched by `device_spec` is invisible to Nova. An alias missing on the
API nodes makes the flavor request unknown. A flavor without the alias is just an ordinary flavor.

## 1. The host: IOMMU and an assignable device

The IOMMU is the part of the server that lets a device read and write a guest's memory directly, without going through
the CPU (direct memory access, DMA), and keeps it away from the rest of the host's memory. Nova's documentation lists three requirements for an x86 Linux compute node: VT-d (or AMD-Vi) enabled in
the BIOS, the IOMMU enabled in the kernel (`intel_iommu=on` or `amd_iommu=on`), and assignable PCIe devices
[CODE 1].

A whole GPU handed to a guest must not be used by a driver on the host. It is bound to `vfio-pci`, the kernel driver
that exposes a device to QEMU. With the `managed` tag left to its default (`yes`), libvirt detaches the device from the
host driver before the guest starts and gives it back afterwards; with `managed: "no"`, Nova assumes the operator
already bound it to `vfio-pci` or to a vendor variant driver [CODE 2].
The vGPU virtual functions of the kernel variant driver use `managed: "no"` in Nova's own examples
[CODE 3].

??? abstract "Sources of this section"

    - **[CODE 1]** `nova/doc/source/admin/pci-passthrough.rst:88-94`
    - **[CODE 2]** `nova/doc/source/admin/pci-passthrough.rst:235-258`
    - **[CODE 3]** `nova/nova/conf/pci.py:328-336`

## 2. The compute node: `[pci] device_spec`

`device_spec` (formerly `passthrough_whitelist`) lists the devices Nova may hand out
[CODE 4]. You match devices by vendor and product, by PCI address, or both:

```ini
[pci]
# every NVIDIA A100 80GB PCIe on this host (vendor 10de, product 20b5)
device_spec = { "vendor_id": "10de", "product_id": "20b5" }
```

The tags you will meet with GPUs [CODE 5]:

| Tag | What it does |
|---|---|
| `managed` | `yes` (default): libvirt detaches and re-attaches the device. `no`: the operator prepared it. |
| `live_migratable` | `yes` only if hardware, driver and hypervisor can migrate the device. Default `no`. |
| `resource_class` | The class used in Placement, when PCI tracking in Placement is on. |
| `traits` | Traits reported on the device's resource provider, for example `CUSTOM_GPU_A100`. |
| `one_time_use` | Keep the device reserved after the instance is deleted, until the operator releases it. |

??? abstract "Sources of this section"

    - **[CODE 4]** `nova/nova/conf/pci.py:178-182`
    - **[CODE 5]** `nova/nova/conf/pci.py:225-292`

## 3. The controllers: `[pci] alias`

The alias gives a name to a kind of device. It is read by **nova-api** (to validate the flavor) and by the compute
nodes, and must be the same everywhere [CODE 6]:

```ini
[pci]
alias = { "name": "a100", "vendor_id": "10de", "product_id": "20b5", "device_type": "type-PCI", "numa_policy": "preferred" }
```

`device_type` is `type-PCI` for an ordinary device, `type-PF` for a whole SR-IOV-capable device, `type-VF` for one
virtual function [CODE 7]. A vGPU delivered as a virtual function is a `type-VF`.

??? abstract "Sources of this section"

    - **[CODE 6]** `nova/doc/source/admin/pci-passthrough.rst:278-294`
    - **[CODE 7]** `nova/nova/conf/pci.py:99-103`

## 4. The flavor

```console
openstack flavor create gpu.a100.1 --vcpus 16 --ram 131072 --disk 100 \
  --property "pci_passthrough:alias"="a100:1"
```

`a100:1` means one device of alias `a100`; `a100:2` would ask for two
[CODE 8].

??? abstract "Sources of this section"

    - **[CODE 8]** `nova/doc/source/admin/pci-passthrough.rst:300-305`

## 5. The scheduler

Nova's default list of scheduler filters does **not** include `PciPassthroughFilter`
[CODE 9]. Without it, the scheduler may pick a host that has no free device and the
boot fails on the compute node. Nova's documentation asks you to add it
[CODE 10]:

```ini
[filter_scheduler]
available_filters = nova.scheduler.filters.all_filters
enabled_filters = ComputeFilter,ComputeCapabilitiesFilter,ImagePropertiesFilter,ServerGroupAntiAffinityFilter,ServerGroupAffinityFilter,PciPassthroughFilter
```

??? abstract "Sources of this section"

    - **[CODE 9]** `nova/nova/conf/scheduler.py:323-333`
    - **[CODE 10]** `nova/doc/source/admin/pci-passthrough.rst:261-276`

## NUMA affinity

A server with two processors has two NUMA nodes; each GPU hangs off one of them. By default, the libvirt driver
requires the device to sit on the same NUMA node as at least one of the instance's CPUs. The policy can be changed per
alias or with the flavor extra spec `hw:pci_numa_affinity_policy` [CODE 11]:

| Policy | Meaning | When it helps |
|---|---|---|
| `required` | Only boot if the device and the instance share a NUMA node. | Best performance; can refuse boots on a busy host. |
| `socket` | The device must share a socket with the instance. | Servers where one socket holds several NUMA nodes. |
| `preferred` | Try to share a NUMA node; boot anyway if not possible. | Fewer refusals, slightly lower performance. |
| `legacy` | Required if the device reports NUMA information, otherwise anywhere. | The behaviour of older releases. |

??? abstract "Sources of this section"

    - **[CODE 11]** `nova/doc/source/admin/pci-passthrough.rst:313-370`

## Tracking in Placement

With `[pci] report_in_placement = true`, nova-compute reports each matched device to Placement: one resource provider
per `type-PCI` or `type-PF` device, named `<hypervisor_hostname>_<pci_address>`; virtual functions are counted on their
parent's provider. The default class is `CUSTOM_PCI_<vendor_id>_<product_id>`
[CODE 12]. Then `[filter_scheduler] pci_in_placement = true`, set on
nova-api, nova-scheduler and nova-conductor, makes the scheduler claim the devices in Placement; enable it only after
every compute node reports [CODE 13].

Two warnings from the source: once `report_in_placement` is enabled on a host, it **cannot be disabled**
[CODE 14]; and removing a device that has allocations is not supported
[CODE 15].

Tracking in Placement is what lets you give **different vGPU profiles** their own class, for example
`CUSTOM_A16_16A` and `CUSTOM_A16_8A` for two kinds of virtual function of the same card
[CODE 16].

??? abstract "Sources of this section"

    - **[CODE 12]** `nova/doc/source/admin/pci-passthrough.rst:405-419`
    - **[CODE 13]** `nova/doc/source/admin/pci-passthrough.rst:479-496`
    - **[CODE 14]** `nova/nova/conf/pci.py:360-366`
    - **[CODE 15]** `nova/doc/source/admin/pci-passthrough.rst:471-477`
    - **[CODE 16]** `nova/doc/source/admin/pci-passthrough.rst:518-552`

## One-time-use devices

A guest has full control of a passed-through GPU, including its memory. With `"one_time_use": true` in the device
specification, Nova leaves the device **reserved** in Placement after the instance is deleted, so that you can wipe or
check it before the next tenant; providers carry the `HW_PCI_ONE_TIME_USE` trait, and you release them by setting
`reserved=0` [CODE 17]. It requires tracking in Placement.

??? abstract "Sources of this section"

    - **[CODE 17]** `nova/doc/source/admin/pci-passthrough.rst:679-762`

## Worked example: one A100 per instance

> [!TIP]
> **On the island.** [The island's assistant](../start/the-island-case.md) gets whole GPUs. Kest prepares the hosts,
> each with four A100 of 80 GB, and Jo writes the Nova settings.

Goal: hosts with four A100 each; flavors with one or two GPUs.

1. **Host.** IOMMU on in the BIOS and on the kernel command line; check with `dmesg | grep -i -e DMAR -e IOMMU`.
2. **Find the IDs.** `lspci -nn -d 10de:` prints `[10de:20b5]` for each A100 80GB PCIe.
3. **Compute nodes:** `device_spec = { "vendor_id": "10de", "product_id": "20b5" }`.
4. **API, scheduler and compute nodes:** the `a100` alias above, and `PciPassthroughFilter` in the scheduler.
5. **Flavors:** `pci_passthrough:alias = a100:1` and `a100:2`.
6. **Check:** after a boot, `openstack server show <id>` is `ACTIVE`, and `nvidia-smi` in the guest lists the GPU.

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. Step 6 needs a host with the hardware, which the maintainers
> do not have.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Common mistakes

- **Alias only on the compute nodes.** The flavor is checked by nova-api: the alias must be there too.
- **Forgetting `PciPassthroughFilter`.** Boots then fail late, on the compute node, instead of being refused early.
- **Turning on `report_in_placement` "to try".** It cannot be turned off on that host.
- **Letting the host's NVIDIA driver grab a GPU meant for passthrough.** The device must be free for `vfio-pci`.

## Check yourself

??? question "On a new GPU host, `lspci` shows four A100, but instances with `pci_passthrough:alias=a100:1` never land on it. Which three pieces of configuration do you check?"

    The **device specification** on that compute node: it must match the vendor and product IDs of the GPUs, or Nova
    does not see them. The **alias** `a100`: the same on the API nodes and on the compute node. The **flavor**: it
    must ask for that alias. Then the scheduler: `PciPassthroughFilter` must be in its filter list.

??? question "Why do boots fail on the compute node instead of being refused by the scheduler?"

    `PciPassthroughFilter` is not in the default list of enabled filters, so the scheduler does not check for a free
    device. Add it.

??? question "What does `one_time_use` let an operator do?"

    Keep a device out of the pool after its instance is deleted, so it can be wiped or checked before the next tenant.

## Go further

- Nova: [Attaching physical PCI devices to guests](https://docs.openstack.org/nova/latest/admin/pci-passthrough.html).
- Next page: [Virtual GPUs in Nova](vgpu.md).
