---
title: "Train across servers"
description: "Training on several GPU servers from OpenStack: why the network between GPUs decides the speed, SR-IOV ports and RDMA for instances, bare-metal GPU servers with Ironic, and NCCL's settings."
tags: [training, rdma, sr-iov, ironic, nccl, networking]
---

# Train across servers

> [!NOTE]
> **In one minute**
>
> - When a model is trained on several servers, the GPUs exchange data **at every step**. The network between servers
>   then sets the pace.
> - For instances, the fast path is **SR-IOV ports** (and RDMA over them); for the fastest results, many teams give
>   whole GPU servers as **bare metal** with Ironic.
> - The training libraries talk through **NCCL**; its settings choose the network to use.

**Before you start.** [Linking GPUs](../hardware/linking-gpus.md), [PCI passthrough in Nova](../gpus/pci-passthrough.md).
Version read for Kolla-Ansible: `22.2.0` ([Sources](../reference/sources.md)).

## Why the network decides

In data-parallel training, every GPU computes on its own share of the data, then all GPUs **average their results**
before the next step. Inside one server, that exchange goes over NVLink; between servers, over the network, which is
much slower ([Linking GPUs](../hardware/linking-gpus.md)). If the exchange takes longer than the computation, GPUs wait.
This is background.

```mermaid
sequenceDiagram
    participant A as Server A (8 GPUs)
    participant B as Server B (8 GPUs)
    loop every training step
        Note over A,B: compute on their own share of the data
        A->>B: exchange results (all-reduce)
        B->>A: exchange results (all-reduce)
        Note over A,B: same averaged update applied everywhere
    end
```

The exchange (*all-reduce*) happens at every step: its duration is paid as many times as there are steps.

## Three ways to give a fast network

| Way | What the instance gets | Gives up |
|---|---|---|
| Ordinary Neutron port (OVS or OVN) | A virtual NIC through the host's virtual switch | Bandwidth and latency; fine for small jobs |
| SR-IOV port (`vnic-type direct`) | A virtual function of the physical NIC, close to line rate; RDMA if the NIC and fabric support it | No security groups; the port is detached during live migration |
| Bare metal (Ironic) | The whole server: GPUs, NVLink, NICs | No virtualization: one tenant per server, no live migration |

The Neutron facts: a port with `--vnic-type direct` gets a virtual function; security groups are not supported with
SR-IOV; direct ports are detached before a live migration and attached again after
[DOC: [Neutron SR-IOV guide](https://docs.openstack.org/neutron/latest/admin/config-sriov.html)]. In Kolla-Ansible,
`enable_neutron_sriov` and `enable_ironic` are off by default.
Remember the trap of Kolla's SR-IOV list if the same hosts pass GPUs through
([Configure with Kolla-Ansible](../gpus/configure-with-kolla.md#the-sr-iov-trap)).

## NCCL: tell it which network to use

NCCL is NVIDIA's library for exchanges between GPUs; training frameworks use it. Three settings help first
[DOC: [NCCL environment variables](https://docs.nvidia.com/deeplearning/nccl/user-guide/docs/env.html)]:

| Variable | What it does |
|---|---|
| `NCCL_DEBUG=INFO` | Prints what NCCL found and chose: the first thing to read when a job is slow |
| `NCCL_SOCKET_IFNAME` | Which IP interfaces to use |
| `NCCL_IB_HCA` | Which RDMA adapters to use |

A job that silently falls back to the slow interface is the most common surprise: check the `NCCL_DEBUG` output.

## Worked example: a 4-instance training job

> [!TIP]
> **The city case.** The city does not train [its assistant](../start/the-city-case.md). This example is for the
> day a team wants to adapt a larger model: Linh builds the training network.

Four instances, each with 8 GPUs (flavor with `pci_passthrough:alias=h100:8`) and two ports: an ordinary port for
management, an SR-IOV port on the training network.

1. Create the SR-IOV ports: `openstack port create --network train-net --vnic-type direct train-0` (one per instance).
2. Boot each instance with both ports.
3. In the job: `NCCL_DEBUG=INFO`, `NCCL_IB_HCA` set to the RDMA device of the SR-IOV port.
4. Read the NCCL output: it must report the RDMA transport, not sockets.

> [!IMPORTANT]
> **Not tested by us.** Whether RDMA works through your NICs' virtual functions
> depends on the NIC, its firmware and the fabric; running it has not been done by the maintainers.
> Tried it? [Tell us](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## When to choose bare metal

- Jobs that use all GPUs of a server for days.
- A fabric (InfiniBand, RoCE) designed for whole servers.
- A team that accepts one tenant per server.

Ironic then enrols the GPU servers like any bare-metal node; the GPUs, NVLink and NICs need no virtualization layer.

## Common mistakes

- **Training on ordinary ports and blaming the GPUs.** Check where time goes before buying hardware.
- **Expecting security groups on SR-IOV ports.** They do not apply; isolate the training network instead.
- **Live-migrating training instances.** Stop at a checkpoint instead ([Lifecycle](../gpus/lifecycle.md)).

## Check yourself

??? question "Why does the network between servers matter for training and much less for serving one model per server?"

    Training exchanges results between all GPUs at every step; a replica on one server exchanges almost nothing with
    other servers.

??? question "What does an SR-IOV port give up?"

    Security groups, and transparent live migration (the port is detached during it).

??? question "A training job on four instances is hardly faster than on one. Each instance has a management port and an SR-IOV port. What do you read first, and what do you expect to find?"

    The output of `NCCL_DEBUG=INFO`, which says which network and transport NCCL chose. A common finding is that the
    job talks over the management port instead of the SR-IOV port: `NCCL_IB_HCA` is not set to the RDMA device of
    the SR-IOV port, or that device is not visible in the guest.

## Go further

- Ironic: [documentation](https://docs.openstack.org/ironic/latest/).
- Next: [Recap of step 4](recap.md), then [5. AI for operators](../operators/index.md).

??? abstract "Sources of this page"

    The files and lines read, section by section. The trees are in [Sources](../reference/sources.md).

    - **Three ways to give a fast network:** `kolla-ansible/ansible/group_vars/all/neutron.yml:5`, `kolla-ansible/ansible/group_vars/all/ironic.yml:2`
