---
title: "Cyborg or Nova alone"
description: "What Cyborg, OpenStack's accelerator service, adds to Nova for GPUs, which instance operations it blocks in 2026.1, what OpenStack 2026.2 changes, and when it is worth deploying."
tags: [gpu, cyborg, nova, accelerators, kolla-ansible, security]
---

# Cyborg or Nova alone

> [!NOTE]
> **In one minute**
>
> - **Cyborg** is OpenStack's accelerator service: it discovers devices with its own agents and hands them to Nova
>   through **device profiles**.
> - For GPUs, Nova alone already does passthrough and vGPU. Cyborg adds a separate inventory and API, at a cost:
>   in 2026.1, an instance with a device profile **cannot be live-migrated, resized, cold-migrated or suspended**.
> - Start with Nova alone. Look at Cyborg when you need its API or devices Nova does not model.

**Before you start.** [PCI passthrough in Nova](pci-passthrough.md), [Virtual GPUs in Nova](vgpu.md).
Version read: Nova `33.0.2`, Kolla-Ansible `22.2.0` ([Sources](../reference/sources.md)).

## What Cyborg is

Cyborg runs an API, a conductor and an **agent on each compute node**. The agent's drivers discover accelerators
(GPUs, FPGAs, SmartNICs) and report them to Placement. An operator writes a **device profile**, a named request
for accelerators, and a flavor points to it with `accel:device_profile`
[CODE 1]. At boot, Nova asks Cyborg for **accelerator requests**
(ARQs), waits until Cyborg has bound them, then attaches the devices.
[DOC: [Cyborg documentation](https://docs.openstack.org/cyborg/latest/)]

```mermaid
flowchart TB
    F["Flavor with<br/>accel:device_profile = gpu-a100"] --> A["1. nova-api asks Cyborg to create<br/>accelerator requests (ARQs) from the profile"]
    A --> S["2. nova-scheduler asks Placement for a host<br/>with the accelerators (Cyborg's inventory)"]
    S --> C["3. nova-compute on the chosen host<br/>asks Cyborg to bind the ARQs"]
    C --> B["4. Cyborg answers: bound,<br/>the device is ready"]
    B --> G["5. nova-compute attaches<br/>the device to the guest"]
```

??? abstract "Sources of this section"

    - **[CODE 1]** `nova/nova/api/validation/extra_specs/accel.py:22`

## What it costs in 2026.1

Nova refuses some operations on an instance whose flavor has a device profile
[CODE 2]:

| Operation | With a device profile, Nova 33.0.2 | Source |
|---|---|---|
| Live migration | Refused | [CODE 3] |
| Resize and cold migration | Refused | [CODE 4] |
| Suspend | Refused | [CODE 5] |
| Rebuild, evacuation | Allowed once all nova-compute services are new enough | [CODE 6] |
| Shelve | Allowed once all nova-compute services are new enough | [CODE 7] |

Compare with [Lifecycle of a GPU instance](lifecycle.md): with Nova alone, cold migration and resize work. For a host
you need to drain, this difference matters more than any feature.

??? abstract "Sources of this section"

    - **[CODE 2]** `nova/nova/compute/api.py:373-392`
    - **[CODE 3]** `nova/nova/compute/api.py:5554`
    - **[CODE 4]** `nova/nova/compute/api.py:4271`
    - **[CODE 5]** `nova/nova/compute/api.py:4842`
    - **[CODE 6]** `nova/nova/compute/api.py:3663`, `nova/nova/compute/api.py:5689`
    - **[CODE 7]** `nova/nova/compute/api.py:4526`

## In Kolla-Ansible

Cyborg is off by default (`enable_cyborg: false`) [CODE 8]. Turning
it on deploys its services; the device profiles and flavors stay yours to write.

> [!NOTE]
> **What changes in 2026.2.**
>
> - Nova 34.0.0's libvirt driver supports **Cyborg-managed mediated devices**: an operator can let Cyborg manage the
>   lifecycle of vGPUs instead of `enabled_mdev_types`, and Nova creates the mdevs before boot. Nova reports a new
>   `OWNER_NOVA` trait on its own providers and requires it in scheduling once all nova-compute services are upgraded,
>   so Nova's and Cyborg's devices never collide
>   [DOC: [Nova 2026.2 release notes](https://docs.openstack.org/releasenotes/nova/2026.2.html)].
> - Cyborg 17.0.0 fixes two security issues: CVE-2026-40214 (users could list, view and delete other projects'
>   accelerator requests) and CVE-2026-40213 (permissive defaults exposed hardware data to low-privilege users). It
>   also changes upgrade steps and policies
>   [DOC: [Cyborg 2026.2 release notes](https://docs.openstack.org/releasenotes/cyborg/2026.2.html)].
>   Before exposing an older Cyborg API to tenants, check whether your version has these fixes.
> - Kolla-Ansible 2026.2 was still a release candidate on 2026-12-06.

??? abstract "Sources of this section"

    - **[CODE 8]** `kolla-ansible/ansible/group_vars/all/cyborg.yml:2`

## When it is worth it

| You need | Nova alone | Cyborg |
|---|---|---|
| Whole GPUs or vGPUs for instances | Yes | Yes |
| Cold migration and resize of GPU instances (2026.1) | Yes | No |
| An API to list and manage accelerators separately from Nova | No | Yes |
| FPGAs or devices with programming steps | No | Yes, with a Cyborg driver |
| Fewer services to run and secure | Yes | No |

## Worked example: a team asks for "Cyborg, because it is the accelerator service"

Ask what they need. If it is "instances with GPUs, and maintenance without surprises", Nova alone gives both on 2026.1.
If it is an inventory API for an FPGA fleet, Cyborg is the tool, and the GPU hosts can stay with Nova alone, on
separate aggregates.

## Common mistakes

- **Mixing Nova-managed and Cyborg-managed devices on one GPU host in 2026.1.** Nothing like the 2026.2 `OWNER_NOVA`
  trait keeps them apart.
- **Choosing Cyborg, then discovering resize is refused.** Check the table above before the design is final.
- **Exposing Cyborg's API without checking the 2026.2 security fixes.**

## Check yourself

??? question "Which operations does Nova 33.0.2 refuse on an instance with a device profile?"

    Live migration, resize and cold migration, and suspend.

??? question "What does the `OWNER_NOVA` trait do in 2026.2?"

    It marks the providers Nova manages, and the scheduler requires it, so Nova-managed and Cyborg-managed devices are
    never confused.

??? question "For plain GPU instances on 2026.1, which do you start with?"

    Nova alone: it does passthrough and vGPU, and keeps cold migration and resize.

## Go further

- Cyborg: [documentation](https://docs.openstack.org/cyborg/latest/).
- Back to [Choose for the context](choosing.md), or on to the [Recap of step 3](recap.md), then [step 4](../run/index.md).
