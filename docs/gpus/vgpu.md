---
title: "Virtual GPUs in Nova"
description: "How Nova creates vGPUs as mediated devices: enabling a vGPU type, one resource provider per physical GPU, flavors, custom classes and traits for several types, SR-IOV GPUs and max_instances, and the limits that remain."
tags: [gpu, nova, vgpu, mdev, placement, flavor]
---

# Virtual GPUs in Nova

> [!NOTE]
> **In one minute**
>
> - With mediated devices, **Nova itself creates the vGPUs** on the host, of a type you enable per physical GPU.
> - Each physical GPU becomes a **child resource provider** in Placement, with a `VGPU` inventory; a flavor asks for
>   `resources:VGPU=1`.
> - **One physical GPU serves one vGPU type at a time.** Changing the type of a GPU that already hosts instances
>   breaks scheduling: plan the types per host before you fill it.

**Before you start.** [How a GPU reaches a guest](four-ways.md) and the vGPU section of
[Sharing a GPU](../hardware/sharing-a-gpu.md). Version read: Nova `33.0.2` ([Sources](../reference/sources.md)).

This page covers the **mdev way**. If your hosts show virtual functions and no mdevs (kernel variant driver), the vGPUs
are configured through [PCI passthrough](pci-passthrough.md) instead.

## What must exist on the host first

Nova does not install anything. The vendor's vGPU manager must be installed and running on the compute node, and the
feature depends on the libvirt version and the device [CODE 1]. On NVIDIA
GPUs that support SR-IOV (Ampere and newer), the virtual functions must also be enabled **at every boot**, for example
with `/usr/lib/nvidia/sriov-manage -e <address>` in a systemd unit
[CODE 2].

??? abstract "Sources of this section"

    - **[CODE 1]** `nova/doc/source/admin/virtual-gpu.rst:18-20`
    - **[CODE 2]** `nova/doc/source/admin/virtual-gpu.rst:33-92`

## Choose a type

A **vGPU type** (or profile) fixes how much GPU memory each vGPU gets, and so how many fit on one card. The host lists
the types it offers as mdev types:

```console
ls /sys/class/mdev_bus/*/mdev_supported_types
cat /sys/class/mdev_bus/0000:84:00.0/mdev_supported_types/nvidia-35/name
cat /sys/class/mdev_bus/0000:84:00.0/mdev_supported_types/nvidia-35/available_instances
```

[CODE 3]. The `name` file holds the vendor's profile name; the
`available_instances` file says how many more vGPUs of that type the GPU can create.

??? abstract "Sources of this section"

    - **[CODE 3]** `nova/doc/source/admin/virtual-gpu.rst:219-241`

## Enable it in nova-compute

```ini
[devices]
enabled_mdev_types = nvidia-35
```

With more than one type, each type gets a section that says which physical GPUs use it, and optionally its own
Placement class [CODE 4]:

```ini
[devices]
enabled_mdev_types = nvidia-35, nvidia-36

[mdev_nvidia-35]
device_addresses = 0000:84:00.0,0000:85:00.0

[mdev_nvidia-36]
device_addresses = 0000:86:00.0
mdev_class = CUSTOM_NVIDIA_36
```

`mdev_class` is `VGPU` by default, or a name starting with `CUSTOM_` [CODE 5]. The same
PCI address under two types stops nova-compute at start [CODE 6].

??? abstract "Sources of this section"

    - **[CODE 4]** `nova/doc/source/admin/virtual-gpu.rst:94-128`
    - **[CODE 5]** `nova/nova/conf/devices.py:97-106`
    - **[CODE 6]** `nova/nova/conf/devices.py:47-48`

## What Placement sees

Since Stein, the compute node is the root resource provider (CPU, memory, disk) and **each physical GPU is a child
provider** named `<host>_pci_<address>`, carrying the `VGPU` inventory
[CODE 7]:

```mermaid
flowchart TB
    ROOT["compute-07 (root provider)<br/>VCPU 48, MEMORY_MB 65442, DISK_GB 49"]
    G1["compute-07_pci_0000_84_00_0<br/>VGPU 16"]
    G2["compute-07_pci_0000_85_00_0<br/>VGPU 16"]
    ROOT --> G1
    ROOT --> G2
```

```console
openstack resource provider list
openstack resource provider inventory list <child provider uuid>
```

These commands come with the `osc-placement` plugin of the OpenStack client.

??? abstract "Sources of this section"

    - **[CODE 7]** `nova/doc/source/admin/virtual-gpu.rst:244-300`

## The flavor

```console
openstack flavor set vgpu_1 --property "resources:VGPU=1"
```

[CODE 8]. Users never see the vGPU types; tie the flavors to host
aggregates if only some hosts have GPUs [CODE 9].

**More than one vGPU per instance.** The NVIDIA driver does not support two vGPUs from the same GPU resource in one
instance, so the flavor must spread them over different providers, with request groups such as
`resources1:VGPU=1` and `resources2:VGPU=1` [CODE 10].

**Several types in one cloud.** Users choose a type through the flavor: either a custom class per type
(`resources:CUSTOM_NVIDIA_36=1`) or a custom trait set on the matching child providers and required by the flavor
(`trait:CUSTOM_NVIDIA_11=required`) [CODE 11].

??? abstract "Sources of this section"

    - **[CODE 8]** `nova/doc/source/admin/virtual-gpu.rst:154-161`
    - **[CODE 9]** `nova/doc/source/admin/virtual-gpu.rst:168-171`
    - **[CODE 10]** `nova/doc/source/admin/virtual-gpu.rst:186-216`
    - **[CODE 11]** `nova/doc/source/admin/virtual-gpu.rst:340-393`

## SR-IOV GPUs: tell Nova how many

On Ampere and newer NVIDIA GPUs with SR-IOV, Nova cannot know how many vGPUs a type can create. Since 2024.1, you set
it with `max_instances` in the type's section; for an A40 with the 2Q profile (24 vGPUs):

```ini
[devices]
enabled_mdev_types = nvidia-558

[mdev_nvidia-558]
max_instances = 24
```

[CODE 12]. Take the number from the
vendor's table of profiles, not from a guess.

??? abstract "Sources of this section"

    - **[CODE 12]** `nova/doc/source/admin/virtual-gpu.rst:412-442`, `nova/nova/conf/devices.py:108-114`

## Limits to know

| Limit | What the source says |
|---|---|
| Changing a GPU's type | Existing instances keep the old type; new requests get NoValidHost. Deploy new types on empty hosts. [CODE 13] |
| Live migration | Supported since 2024.1 with libvirt 8.6.0, QEMU 8.1.0 and Linux 5.18 on both hosts, one common type (or custom classes or traits), and larger downtime settings for NVIDIA. [CODE 14] |
| Multi-create | `--max 2` can fail if the total does not fit on one physical GPU. [CODE 15] |
| Licence | The guest needs a vendor licence; an unlicensed NVIDIA guest is degraded. [DOC: [NVIDIA licensing](https://docs.nvidia.com/vgpu/21.0/grid-licensing-user-guide/intro-to-grid-licensing.html)] |

Suspend, resize, cold migration and rescue with vGPUs, once listed as limits, were fixed between Rocky and Yoga
[CODE 16]. Migration is the subject of
[Lifecycle of a GPU instance](lifecycle.md).

> [!NOTE]
> **What changes in 2026.2.** Nova 34.0.0 lets **Cyborg** manage mediated devices as an alternative to
> `enabled_mdev_types`, and reports a new `OWNER_NOVA` trait on the providers Nova manages so that the two never
> compete for the same GPU [DOC: [Nova 2026.2 release notes](https://docs.openstack.org/releasenotes/nova/2026.2.html)].
> See [Cyborg or Nova alone](cyborg.md).

??? abstract "Sources of this section"

    - **[CODE 13]** `nova/doc/source/admin/virtual-gpu.rst:143-151`
    - **[CODE 14]** `nova/doc/source/admin/virtual-gpu.rst:444-470`
    - **[CODE 15]** `nova/doc/source/admin/virtual-gpu.rst:520-532`
    - **[CODE 16]** `nova/doc/source/admin/virtual-gpu.rst:474-512`

## Worked example: an L40S host cut into 4 vGPUs of 12 GB

1. On the host, with the vGPU manager installed, read `mdev_supported_types` (or the virtual functions, if the kernel
   variant driver is in use) and find the 12 GB profile and its mdev type, say `nvidia-1000`.
2. In nova-compute: `enabled_mdev_types = nvidia-1000`, and, because the card is an SR-IOV GPU,
   `[mdev_nvidia-1000] max_instances = 4`.
3. Restart nova-compute; `openstack resource provider inventory list` on the GPU's child provider shows `VGPU 4`.
4. Flavor: `resources:VGPU=1`, tied to an aggregate of GPU hosts.

The type name `nvidia-1000` is a placeholder: the real name comes from the host.

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. A run on real hardware has not been done by the maintainers.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Common mistakes

- **Changing `enabled_mdev_types` on a host that runs vGPU instances.** New boots fail on the GPUs still holding the
  old type.
- **Forgetting `max_instances` on SR-IOV GPUs.** Nova cannot guess the count and the inventory is wrong.
- **Asking for `resources:VGPU=2` in one group.** The driver gives one vGPU per GPU resource; use two request groups.
- **Forgetting to enable the virtual functions after a reboot.** No VFs, no vGPUs: automate it with a systemd unit.

## Check yourself

??? question "Where does the `VGPU` inventory live in Placement?"

    On a child resource provider per physical GPU, under the compute node's root provider.

??? question "Why should a new vGPU type go on a new or empty host?"

    A physical GPU serves one type at a time; instances already on the old type keep the GPU, and requests for the new
    type find no room.

??? question "A host has two L40S, each cut into four vGPUs of 12 GB. How many instances with `resources:VGPU=1` can it run? A team then asks for 24 GB vGPUs on that host: what do you answer?"

    Eight: four per physical GPU, and each physical GPU is its own provider in Placement. For 24 GB vGPUs, one
    physical GPU must change type, because a GPU serves one type at a time. Do it on a GPU with no instance, or
    better on an empty host: changing the type of a GPU that hosts instances breaks scheduling.

## Go further

- Nova: [Attaching virtual GPU devices to guests](https://docs.openstack.org/nova/latest/admin/virtual-gpu.html).
- Next page: [Scheduling and capacity](scheduling.md).
