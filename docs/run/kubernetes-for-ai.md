---
title: "Kubernetes for AI"
description: "A Kubernetes cluster on OpenStack GPU instances: why teams use it for AI, what the NVIDIA GPU Operator installs in the guest, how GPUs are requested by pods, and the link with the academy's OKD section."
tags: [kubernetes, gpu-operator, okd, inference, gpu]
---

# Kubernetes for AI

> [!NOTE]
> **In one minute**
>
> - Many AI platforms run on **Kubernetes**: it restarts servers, spreads replicas and rolls out new models.
> - On OpenStack, the Kubernetes worker nodes are **GPU instances**. Inside them, the **NVIDIA GPU Operator** installs
>   what pods need to use the GPU.
> - Two layers schedule GPUs: **Nova** gives GPUs to instances, **Kubernetes** gives them to pods. Keep them aligned.

**Before you start.** [Serve a model](serve-a-model.md), [3. GPUs in OpenStack](../gpus/index.md). For Kubernetes on
OpenStack in general, the academy's [OKD section](https://academy.ozarland.com/okd/).

## Two schedulers, one GPU

```mermaid
flowchart TB
    subgraph OS["OpenStack: Nova places GPUs on instances"]
        F["Flavor gpu.l40s.1"] --> I["Instance on a<br/>host with a free GPU"]
    end
    subgraph K8S["Kubernetes: places pods on nodes"]
        N["Worker node gpu-worker-1<br/>advertises nvidia.com/gpu: 1"]
        P["Pod asks for<br/>nvidia.com/gpu: 1"] --> N
    end
    I -->|"joins the cluster"| N
```

Nova decides which host gives a GPU to the instance. Kubernetes decides which pod uses that GPU. A pod asking for a
GPU waits in `Pending` if no worker node advertises a free one; the fix is on the OpenStack side (another GPU worker).

## What the GPU Operator installs

The NVIDIA GPU Operator manages, inside the Kubernetes nodes: the NVIDIA driver, the Kubernetes device plugin, the
NVIDIA Container Toolkit, node labelling (GPU Feature Discovery) and DCGM-based monitoring
[DOC: [About the NVIDIA GPU Operator](https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/latest/index.html)].
Its common scenarios apply to bare metal or to **virtual machines with GPU passthrough**; if the driver is already in
the image, it is installed with `driver.enabled=false`
[DOC: [Installing the NVIDIA GPU Operator](https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/latest/getting-started.html)].
Worker nodes on vGPU need the vGPU guest driver and its licence; NVIDIA documents that case separately.

## A pod that uses a GPU

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: vllm
spec:
  containers:
    - name: vllm
      image: vllm/vllm-openai:v0.34.0
      args: ["--model", "Qwen/Qwen3-8B"]
      resources:
        limits:
          nvidia.com/gpu: 1
```

`nvidia.com/gpu` is the resource advertised by NVIDIA's device plugin. In production, a Deployment with several
replicas and a Service in front replaces this single pod. The image is pinned to a version, as on
[Serve a model](serve-a-model.md#worked-example-an-8b-model-on-one-gpu-instance).

A device plugin only counts GPUs: a pod asks for "one GPU", whatever its model or memory. Kubernetes has a richer way,
**Dynamic Resource Allocation** (DRA), whose APIs became generally available in Kubernetes 1.34: a pod describes the
device it needs, with its attributes, and the scheduler finds one that matches
[DOC: [Kubernetes v1.34: DRA has graduated to GA](https://kubernetes.io/blog/2025/09/01/kubernetes-v1-34-dra-updates/)].
The device plugin still works; DRA is where GPU scheduling in Kubernetes is going
([GPUs in Kubernetes with DRA](gpus-in-kubernetes-with-dra.md)).

## Building the cluster on OpenStack

| Choice | What it means |
|---|---|
| A Kubernetes distribution installed on instances | Your tooling (Cluster API, OKD's installer, others) creates the instances, including GPU workers with GPU flavors. |
| Magnum | OpenStack's container cluster service; off by default in Kolla-Ansible (`enable_magnum: false`) [CODE 1]. |

Whichever you choose, put GPU workers in their **own node group**, with a GPU flavor, so the cluster can add GPU
workers without touching the others. The academy's OKD section describes OKD on OpenStack and the OpenStack operators
([OKD](https://academy.ozarland.com/okd/)).

??? abstract "Sources of this section"

    - **[CODE 1]** `kolla-ansible/ansible/group_vars/all/magnum.yml:2`

## Worked example: from Pending to Running

A pod asks for `nvidia.com/gpu: 1` and stays `Pending`.

1. `kubectl describe pod vllm`: the event says no node has enough `nvidia.com/gpu`.
2. `kubectl describe node gpu-worker-1`: `nvidia.com/gpu` is 0 under Allocatable → the GPU Operator's pods are not
   ready on that node; `kubectl get pods -n gpu-operator` shows which one.
3. If all GPU workers are full, add one: a new instance with the GPU flavor, which Nova places on a host with a free
   GPU ([Scheduling and capacity](../gpus/scheduling.md)).

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. Running these steps on a real cluster has not been done by
> the maintainers.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Common mistakes

- **GPU workers in the same node group as CPU workers.** Scaling then creates GPU instances for nothing, or none when
  needed.
- **Installing the driver twice** (in the image and by the Operator) without `driver.enabled=false`.
- **Looking only at Kubernetes** when pods are `Pending`: the missing GPU may be a missing OpenStack instance.

## Check yourself

??? question "Which layer decides on which compute host a GPU worker runs?"

    Nova, when the instance is created with a GPU flavor.

??? question "Name three things the GPU Operator manages."

    The NVIDIA driver, the device plugin, the NVIDIA Container Toolkit (also GPU Feature Discovery and DCGM monitoring).

??? question "A cluster has three GPU workers, each an instance with one GPU. Four pods each ask for `nvidia.com/gpu: 1`. What happens to the fourth, and who can fix it?"

    It stays `Pending`: the three GPUs are taken. Kubernetes cannot create a GPU. Someone adds a fourth worker, an
    instance with the GPU flavor, and Nova must find a host with a free GPU for it. If OpenStack has no free GPU,
    the answer is in the capacity of the cloud, not in Kubernetes.

## Go further

- Next page: [GPUs in Kubernetes with DRA](gpus-in-kubernetes-with-dra.md).
