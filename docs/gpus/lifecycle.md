---
title: "Lifecycle of a GPU instance"
description: "What happens to a GPU instance on live migration, cold migration, resize, evacuation and shelve, for passthrough and for vGPU, and how to drain a GPU host for maintenance."
tags: [gpu, nova, live-migration, cold-migration, evacuate, maintenance, vgpu, pci-passthrough]
---

# Lifecycle of a GPU instance

> [!NOTE]
> **In one minute**
>
> - **Cold operations** (cold migration, resize, evacuation, shelve and unshelve) work for GPU instances, as long as
>   the destination has a free device of the right kind.
> - **Live migration** is the exception: refused for passed-through devices unless they are declared live-migratable,
>   possible for vGPUs through mediated devices with recent libvirt, QEMU and kernel on both hosts.
> - Draining a GPU host is therefore mostly a **planned stop and restart** of the GPU instances, and it needs free GPUs
>   of the same kind elsewhere.

**Before you start.** [PCI passthrough in Nova](pci-passthrough.md), [Virtual GPUs in Nova](vgpu.md). For live
migration itself, the academy's [Live migration](https://academy.ozarland.com/advanced/live-migration/what-moves/) pages.
Version read: Nova `33.0.2` ([Sources](../reference/sources.md)).

## Why a GPU is hard to move live

Live migration copies the guest's memory while it runs, then switches over. A GPU has **its own memory and state**,
inside the card, that the hypervisor cannot read like RAM. To move it live, the device driver on the host must be
able to save and restore that state; this is what the vendor's migration support provides, and it is why each case
below has conditions.

## Operation by operation

| Operation | Whole GPU or VF by passthrough | vGPU as mediated device |
|---|---|---|
| Live migration | Refused, unless the alias asks for `live_migratable` devices (and the hardware supports it). | Possible with libvirt 8.6.0, QEMU 8.1.0, Linux 5.18 on both hosts and a common type. |
| Cold migration and resize | A device is claimed on the destination; works if one is free. | Works since Ussuri. |
| Evacuation | A device is claimed on the destination. | Works if a GPU of the same type is free. |
| Shelve, unshelve | The device is released at shelve-offload and claimed again at unshelve. | Same. |
| Suspend | Works for passthrough. | Works since Yoga. |

The sources of the table:

- **Passthrough and live migration.** The conductor refuses the live migration of an instance whose flavor PCI request
  does not explicitly ask for live-migratable devices [CODE 1]; the
  `live_migratable` tag exists in `device_spec` and in the alias [CODE 2]. Saying `yes` is a promise about your hardware and driver, not a feature Nova adds.
- **vGPU and live migration.** The libvirt driver checks the minimum versions on the source and the destination
  before starting [CODE 3];
  the documentation adds the kernel version, the type rule and the NVIDIA downtime settings
  [CODE 4].
- **vGPU and cold operations.** Resize and cold migration were fixed in Ussuri, suspend in Yoga
  [CODE 5]. On suspend, the libvirt driver detaches the PCI devices
  and the mediated devices from the guest, and attaches them again on resume
  [CODE 6].
- **Cold migration, resize, evacuation, unshelve** go through the scheduler again, so the destination must have a
  free device; this is the reason step 2 of the drain below counts the room first.

NVIDIA also documents which of its vGPU releases and GPUs support live migration on KVM
[DOC: [NVIDIA vGPU for KVM release notes](https://docs.nvidia.com/vgpu/latest/grid-vgpu-release-notes-generic-linux-kvm)].
Check your exact combination there before you promise live migration to users.

> [!NOTE]
> **What changes in 2026.2.** A device claimed on the destination of a **failed evacuation**, including an SR-IOV
> vGPU, was not freed; Nova 34.0.0 fixes it
> [DOC: [Nova 2026.2 release notes](https://docs.openstack.org/releasenotes/nova/2026.2.html)]. On 2026.1, check the
> destination's usage in Placement after a failed evacuation.

??? abstract "Sources of this section"

    - **[CODE 1]** `nova/nova/conductor/tasks/live_migrate.py:227-259`
    - **[CODE 2]** `nova/nova/conf/pci.py:143-156`, `nova/nova/conf/pci.py:256-265`
    - **[CODE 3]** `nova/nova/virt/libvirt/driver.py:229-230`, `nova/nova/virt/libvirt/driver.py:10965-10998`
    - **[CODE 4]** `nova/doc/source/admin/virtual-gpu.rst:444-470`
    - **[CODE 5]** `nova/doc/source/admin/virtual-gpu.rst:474-503`
    - **[CODE 6]** `nova/nova/virt/libvirt/driver.py:4469-4480`

## Draining a GPU host

A host must be emptied for a kernel update, a firmware update of the GPUs, or a hardware repair.

1. **Stop new arrivals.** `openstack compute service set --disable --disable-reason "maintenance" <host> nova-compute`.
2. **Count the room.** For each GPU flavor on the host, check that other hosts can take its instances:
   `openstack allocation candidate list --resource VGPU=1` (or the passthrough class), once per instance to move.
3. **Agree a window with the owners.** Without live migration, every GPU instance restarts.
4. **Move.** Live-migrate what can be, cold-migrate the rest (`openstack server migrate <id>`, then confirm the
   resize), one instance at a time, checking each one is `ACTIVE` and its GPU visible in the guest.
5. **Check the host is empty**, do the work, then enable the service again.

```mermaid
flowchart TB
    D["Disable nova-compute on the host"] --> C{"Free GPUs of the same kind<br/>elsewhere for every instance?"}
    C -->|no| STOP["Stop: add capacity or<br/>agree a longer window"]
    C -->|yes| O["Window agreed with the owners"]
    O --> L{"For each instance:<br/>live migration possible?"}
    L -->|"yes: vGPU mdev, versions met"| LM["Live-migrate"]
    L -->|"no"| CM["Cold-migrate, or stop<br/>at a checkpoint"]
    LM --> V["Check: ACTIVE, GPU visible in the guest"]
    CM --> V
    V --> E{"Host empty?"}
    E -->|no| L
    E -->|yes| W["Do the work, check the GPUs,<br/>enable the service"]
```

The OzarLand skill `openstack-maintenance-planning` covers maintenance campaigns, including GPU instances
([Skills](https://academy.ozarland.com/skills/)).

**Training jobs.** A training run on several GPU instances usually saves **checkpoints**. Agreeing with the team to
stop at a checkpoint is often simpler and safer than any migration: the job restarts from the checkpoint on other
hosts.

## Worked example: one host, three kinds of instance

> [!TIP]
> **On the island.** Kest must empty a GPU host for a firmware update. The replicas of [the island's
> assistant](../start/the-island-case.md) are of the second kind in the table: a whole GPU by passthrough.

A host runs: two inference instances on vGPUs (L40S, same type everywhere, libvirt 10 and QEMU 9 on all hosts), one
instance with a whole H100 by passthrough, one training instance with two H100s.

| Instance | Plan |
|---|---|
| Two vGPU inference instances | Live migration, one at a time, to hosts with a free vGPU of the same type. |
| One H100 passthrough | Cold migration in an agreed window; the destination needs one free H100 on the right NUMA node. |
| Training, two H100 | Ask the team to stop at a checkpoint; cold-migrate or rebuild after the work. |

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. Whether your NVIDIA release supports vGPU live migration on
> your GPU must be checked in the vendor table; running it has not been done by the maintainers.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Common mistakes

- **Setting `live_migratable: yes` "to unblock" migrations.** The guest may crash or lose its GPU state if the
  hardware cannot do it.
- **Disabling the host without checking spare GPUs.** Cold migrations then fail with NoValidHost halfway through.
- **Forgetting the restart.** Cold migration stops the guest: tell the owners before, not after.

## Check yourself

??? question "Why does Nova refuse to live-migrate an instance with a passed-through GPU by default?"

    The flavor's PCI request does not ask for live-migratable devices, and the conductor refuses such requests; the
    device's state cannot be moved without hardware and driver support.

??? question "What must both hosts have for a vGPU live migration?"

    libvirt 8.6.0, QEMU 8.1.0 and Linux 5.18 or newer, and a common vGPU type (or custom classes or traits that select
    it).

??? question "A host with four A100 runs four one-GPU instances by passthrough. The other three hosts have 1, 0 and 2 free A100. Can you empty the host?"

    Not yet. Four instances must move, and only three A100 are free elsewhere. Three cold migrations would work and
    the fourth would fail with NoValidHost. Free one more GPU first, or agree with an owner to stop one instance
    during the work. Count the free GPUs of the same kind before you disable the host.

## Go further

- Nova: [Live migration of PCI devices](https://docs.openstack.org/nova/latest/admin/pci-passthrough.html).
- Next page: [Choose for the context](choosing.md).
