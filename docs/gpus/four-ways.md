---
title: "How a GPU reaches a guest"
description: "The four ways a GPU reaches an OpenStack instance (passthrough, vGPU through mediated devices, vGPU through SR-IOV virtual functions, MIG-backed vGPU) and what the host, the guest and Nova each see."
tags: [gpu, nova, pci-passthrough, vgpu, mdev, sr-iov, mig]
---

# How a GPU reaches a guest

> [!NOTE]
> **In one minute**
>
> - Nova has **two mechanisms** for GPUs: **PCI passthrough** (`[pci]` options) and **virtual GPUs through mediated
>   devices** (`[devices]` options).
> - A vGPU on a recent NVIDIA GPU can arrive through **either** mechanism, depending on the host driver: as a mediated
>   device, or as an SR-IOV virtual function handed through like a PCI device.
> - Knowing which one your hosts use is the first question; the rest of this step depends on it.

**Before you start.** [Sharing a GPU](../hardware/sharing-a-gpu.md) and [The software stack](../hardware/software-stack.md).
Version read: Nova `33.0.2` ([Sources](../reference/sources.md)).

## Two mechanisms in Nova

| Mechanism | Configured in | What Nova hands to libvirt | Resource class in Placement |
|---|---|---|---|
| PCI passthrough | `[pci] device_spec` and `[pci] alias` | A PCI device (a whole GPU, or a virtual function) | `CUSTOM_PCI_<vendor>_<product>` or a chosen class, when PCI tracking in Placement is on |
| Mediated devices (mdev) | `[devices] enabled_mdev_types` | A mediated device created from a GPU | `VGPU`, or a `CUSTOM_` class per type |


## The four ways, as Nova sees them

| Way | On the host | In the guest | Nova mechanism |
|---|---|---|---|
| **Full passthrough** | The GPU bound to `vfio-pci`, no vendor driver | The whole GPU, vendor driver | PCI passthrough |
| **vGPU as mediated device** | Vendor vGPU manager; Nova creates mdevs of the enabled type | A vGPU, vendor guest driver | `[devices] enabled_mdev_types` |
| **vGPU as SR-IOV virtual function** | Vendor vGPU manager with a kernel variant driver; virtual functions, no mdev | A vGPU, vendor guest driver | PCI passthrough of the virtual function |
| **MIG-backed vGPU** | MIG instances, then vGPUs on them, through either of the two above | A vGPU on one MIG instance | Same as the vGPU way the host uses |

```mermaid
flowchart TB
    GPU["Physical GPU on the compute node"]
    GPU -->|"bound to vfio-pci"| W1["Whole GPU"]
    GPU -->|"vGPU manager, mdev"| W2["Mediated devices"]
    GPU -->|"vGPU manager, kernel variant driver"| W3["SR-IOV virtual functions"]
    GPU -.->|"MIG instances first"| MIG["MIG instances"]
    MIG -.-> W2
    MIG -.-> W3
    W1 -->|"[pci] device_spec + alias"| PT["Nova: PCI passthrough"]
    W3 -->|"[pci] device_spec + alias"| PT
    W2 -->|"[devices] enabled_mdev_types"| MD["Nova: mediated devices"]
    PT --> VM["Guest with its GPU or vGPU"]
    MD --> VM
%% narrow:
%% flowchart TB
%%     GPU["Physical GPU<br/>on the compute node<br/>(cut into MIG instances first,<br/>for MIG-backed vGPUs)"]
%%     GPU -->|"bound to<br/>vfio-pci"| W1["Whole<br/>GPU"]
%%     GPU -->|"vGPU manager,<br/>mdev"| W2["Mediated<br/>devices"]
%%     GPU -->|"vGPU manager,<br/>kernel variant<br/>driver"| W3["SR-IOV<br/>virtual<br/>functions"]
%%     W1 -->|"[pci]"| PT["Nova: PCI passthrough<br/>device_spec + alias"]
%%     W3 -->|"[pci]"| PT
%%     W2 -->|"[devices]"| MD["Nova: mediated<br/>devices<br/>enabled_mdev_types"]
%%     PT --> VM["Guest with its GPU or vGPU"]
%%     MD --> VM
```

Dotted arrows: MIG is prepared on the host, under either vGPU way; Nova never sees it.

## How to tell which way a host uses

Nova's documentation gives the sign: after installing the NVIDIA driver, if no mdev is visible but virtual functions
are present under a path like `/sys/bus/pci/devices/0000:25:00.4/nvidia`, the **kernel variant driver** (a
vendor-specific version of the kernel's `vfio-pci` driver, which exposes each vGPU as a virtual function) is in use, most
likely on Ubuntu Noble or RHEL 10; the host is then configured through PCI passthrough. NVIDIA calls this the vendor-specific VFIO framework
[DOC: [NVIDIA vGPU known issue](https://docs.nvidia.com/vgpu/latest/known-issues/bug-3856353-vendor-specific-vfio-vgpus-do-not-support-console-vnc.html)].

Read-only checks on a compute node:

```console
# Mediated device types offered by the GPUs (mdev way)
ls /sys/class/mdev_bus/*/mdev_supported_types

# Virtual functions of a GPU and the driver bound to them (SR-IOV way)
lspci -nnk -d 10de:
```

`10de` is NVIDIA's PCI vendor ID. The first command is the one Nova's documentation uses to discover vGPU types.

## Why it matters

The two mechanisms differ in almost everything an operator touches: configuration sections, resource classes,
flavors, and what happens on migration. The next pages take them one by one:
[PCI passthrough in Nova](pci-passthrough.md) and [Virtual GPUs in Nova](vgpu.md).

## Common mistakes

- **"vGPU means `enabled_mdev_types`."** On hosts with the kernel variant driver there are no mdevs; the vGPUs are
  virtual functions consumed through PCI passthrough.
- **"Passthrough means no vendor software on the host."** True for a whole GPU. A virtual function used as a vGPU still
  needs the vendor's vGPU manager on the host.
- **"MIG is configured in Nova."** Nova never sees MIG. The host's vendor software builds MIG instances and vGPUs on
  them; Nova consumes the result as mdevs or virtual functions.

## Check yourself

??? question "A compute node shows NVIDIA virtual functions but `/sys/class/mdev_bus` is empty. Which Nova options will you use?"

    `[pci] device_spec` and `[pci] alias`: the vGPUs are virtual functions handed through by PCI passthrough.

??? question "Which resource class does a vGPU created as a mediated device get by default?"

    `VGPU`, unless `mdev_class` sets a `CUSTOM_` class for that type.

??? question "Where is MIG configured?"

    On the host, with the vendor's tools. Nova consumes the resulting vGPUs without knowing they sit on MIG instances.

## Go further

- Next page: [PCI passthrough in Nova](pci-passthrough.md).

??? abstract "Sources of this page"

    The files and lines read, section by section. The trees are in [Sources](../reference/sources.md).

    - **Two mechanisms in Nova:** `nova/nova/conf/pci.py:24`, `nova/nova/conf/pci.py:178`, `nova/nova/conf/devices.py:20`, `nova/nova/conf/devices.py:97-106`
    - **How to tell which way a host uses:** `nova/doc/source/admin/virtual-gpu.rst:400-410`, `nova/doc/source/admin/virtual-gpu.rst:219-241`
