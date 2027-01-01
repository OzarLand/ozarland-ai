---
title: "Operate it"
description: "Running an AI platform on OpenStack day to day: what to watch on GPUs and inference servers, XID errors, maintenance windows, and the typical failures with where to look."
tags: [operations, monitoring, dcgm, prometheus, maintenance, troubleshooting]
---

# Operate it

> [!NOTE]
> **In one minute**
>
> - Watch three layers: **OpenStack** (GPUs placed and free), **the GPU** (memory, utilisation, errors), **the
>   service** (latency, requests waiting).
> - On the GPU, **XID errors** are the signal that matters most: they report driver and hardware faults.
> - Plan maintenance with the users: GPU instances restart, and spare capacity decides whether they notice.

**Before you start.** [Lifecycle of a GPU instance](../gpus/lifecycle.md), [Serve a model](serve-a-model.md)
and [Size an inference platform](size-a-platform.md).

## Three layers to watch

| Layer | What | From where |
|---|---|---|
| OpenStack | GPU inventory, used, free per class; instances in ERROR | Placement (`openstack resource provider usage show`), Nova |
| GPU | Memory used and free, utilisation, temperature, power, XID errors | DCGM exporter in the guest (or on bare metal), `nvidia-smi` |
| Service | Time to first token, tokens per second, requests waiting, errors | The inference server's metrics |

```mermaid
flowchart TB
    subgraph SVC["Service (platform team)"]
        S1["Time to first token"] & S2["Requests waiting"] & S3["Errors"]
    end
    subgraph GPUL["GPU (inside the instance)"]
        G1["Memory used"] & G2["Utilisation"] & G3["XID errors"] & G4["Temperature, power"]
    end
    subgraph OSL["OpenStack (operator)"]
        O1["GPUs free per class"] & O2["Instances in ERROR"] & O3["Host health"]
    end
    SVC --> GPUL --> OSL
%% narrow:
%% flowchart TB
%%     SVC["Service (platform team)<br/>time to first token,<br/>requests waiting, errors"]
%%     GPUL["GPU (inside the instance)<br/>memory used, utilisation,<br/>XID errors, temperature, power"]
%%     OSL["OpenStack (operator)<br/>GPUs free per class,<br/>instances in ERROR, host health"]
%%     SVC --> GPUL --> OSL
```

Read from the top when users complain, from the bottom when a host alerts.

The DCGM exporter publishes, by default, among others: `DCGM_FI_DEV_GPU_UTIL`, `DCGM_FI_DEV_FB_USED`,
`DCGM_FI_DEV_FB_FREE`, `DCGM_FI_DEV_GPU_TEMP`, `DCGM_FI_DEV_POWER_USAGE` and `DCGM_FI_DEV_XID_ERRORS`
[DOC: [DCGM exporter metrics](https://docs.nvidia.com/datacenter/dcgm/latest/reference/dcgm-exporter-metrics.html)].
The GPU Operator installs it in Kubernetes ([Kubernetes for AI](kubernetes-for-ai.md)). Kolla-Ansible can deploy
Prometheus for the OpenStack side (`enable_prometheus`, off by default).

**Who sees what.** With passthrough or vGPU, the GPU metrics live **inside the instance**: the tenant collects them.
The operator sees the host side (Placement, Nova, host logs). Agree with the platform teams which metrics they share.

## Read GPU memory correctly

An inference server reserves GPU memory at start, so "memory used" stays near 90% even when idle
([Serve a model](serve-a-model.md)). Watch the **service** metrics for saturation (requests waiting, time to first
token), not GPU memory.

## Typical failures

| Symptom | Likely cause | Where to look |
|---|---|---|
| New GPU instance: NoValidHost | No free GPU of that kind, or type/NUMA mismatch | [Scheduling and capacity](../gpus/scheduling.md) |
| Instance boots, no GPU in the guest | Driver missing or wrong in the image; vGPU without licence | `nvidia-smi` and `dmesg` in the guest |
| XID errors, then the server crashes | Driver or hardware fault | DCGM `DCGM_FI_DEV_XID_ERRORS`, guest and host logs; NVIDIA's XID catalogue |
| Out-of-memory at start | Model plus KV cache larger than the GPU | `--max-model-len`, more GPUs per replica ([Size a platform](size-a-platform.md)) |
| Slow answers, GPU not busy | Requests not reaching the server, or one replica overloaded and others idle | Load balancer, replica metrics |
| Slow training | Exchanges on the wrong network | `NCCL_DEBUG=INFO` ([Train across servers](train-across-servers.md)) |

## Maintenance windows

1. **Before.** Check spare GPUs of each kind; tell the platform teams which instances restart and when.
2. **During.** Drain the host as in [Lifecycle](../gpus/lifecycle.md#draining-a-gpu-host); the serving platform shifts
   traffic to the remaining replicas.
3. **After.** Check the GPUs on the host (driver loaded, no XID errors), enable the service, then let the platform
   return to its normal number of replicas.

Firmware and driver updates of GPU hosts are changes like any other: the OzarLand skills `openstack-change-review` and
`openstack-maintenance-planning` help prepare them ([Skills](https://academy.ozarland.com/skills/)).

## Worked example: a Monday-morning alert

> [!TIP]
> **The city case.** Ren is on call. One Monday, [the city's
> assistant](../start/the-city-case.md) and its three replicas raise this alert.

The time to first token of the city's assistant triples at 9:00.

1. **Service:** requests waiting grow on one replica out of three; the other two are idle → the load balancer sends
   everything to one replica.
2. **GPU:** no XID errors, utilisation high on the busy replica only. The GPUs are fine.
3. **Fix:** restore the balancing; no OpenStack change needed.

> [!IMPORTANT]
> **Not tested by us.** The scenario is an illustration, not an incident seen
> on a real platform.
> Tried it? [Tell us](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## A first set of alerts

| Alert | Why | Who acts |
|---|---|---|
| XID errors on a GPU | Driver or hardware fault, often before a crash | Platform team, then operator if the host is at fault |
| Requests waiting above a threshold for several minutes | Users wait: add a replica or find the imbalance | Platform team |
| Free GPUs of a class below the spare kept | The next failure or maintenance will hurt | Operator |
| GPU temperature or power at its limit | The GPU slows itself down | Operator, with the data centre |
| Licence not obtained (vGPU) | The guest runs degraded | Operator (licence server) and image owner |

Start with few alerts that someone acts on, rather than many that everyone ignores.

## Common mistakes

- **Alerting on GPU memory used.** It is reserved by design.
- **Ignoring XID errors** until the server crashes.
- **Maintenance without spare.** The users notice every restart.

## Check yourself

??? question "The time to first token doubles. Requests waiting grow on all three replicas, the GPUs are busy, and there is no XID error. What is it, and what do you do?"

    Saturation, not a fault. No XID error rules out the driver and the hardware (XID errors are the signal for
    those), and all replicas are loaded alike, so the balancing works. More requests arrive than the platform was
    sized for: find who sends them, add a replica if the peak is real, and run the sizing again.

??? question "Why is 'GPU memory used' a poor saturation signal for an inference server?"

    The server reserves most of the memory at start; use requests waiting and time to first token instead.

??? question "With passthrough, who collects the GPU metrics?"

    The tenant, inside the instance; the operator sees the OpenStack and host side.

## Go further

- Next page: [An AI gateway for many teams](ai-gateway.md), the first page of "At scale".

??? abstract "Sources of this page"

    The files and lines read, section by section. The trees are in [Sources](../reference/sources.md).

    - **Three layers to watch:** `kolla-ansible/ansible/group_vars/all/prometheus.yml:2`
