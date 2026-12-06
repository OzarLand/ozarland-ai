---
title: "GPUs in Kubernetes with DRA"
description: "Dynamic Resource Allocation (DRA) in Kubernetes: what it changes compared with the device plugin, the NVIDIA DRA driver, and how it fits with GPU flavors in Nova."
tags: [kubernetes, gpu, dra, nvidia, scheduling]
---

# GPUs in Kubernetes with DRA

> [!NOTE]
> **In one minute**
>
> - The **device plugin** lets a pod ask for "one GPU", a number. **Dynamic Resource Allocation** (DRA) lets it
>   describe the GPU it needs: model, memory, a MIG slice.
> - DRA's APIs are **generally available since Kubernetes 1.34**; NVIDIA's GPU Operator offers a DRA driver as an
>   alternative to its device plugin.
> - On OpenStack, nothing changes below: **Nova still decides** which GPU each worker instance gets. DRA decides which
>   pod uses it.

**Before you start.** [Kubernetes for AI](kubernetes-for-ai.md).

## What the device plugin cannot say

With the device plugin, a pod asks for `nvidia.com/gpu: 1`. Every GPU of the cluster is the same to the scheduler.
To get "an H100, not an L40S" or "a GPU with at least 80 GB", operators add node labels and selectors by hand, and
each MIG profile becomes a separate resource name. It works, but the knowledge lives outside the request.

## What DRA adds

DRA, in the `resource.k8s.io` API group, moves the description into Kubernetes objects:

| Object | Who writes it | What it is |
|---|---|---|
| ResourceSlice | The driver, on each node | The devices the node has, with their attributes (model, memory, MIG profile) |
| DeviceClass | The administrator, or the driver | A kind of device, such as "an NVIDIA GPU" |
| ResourceClaim, or ResourceClaimTemplate | The user | "I need one device of this class, matching these attributes" |

The scheduler matches claims with devices. A claim can be shared by several containers or pods. The APIs became
generally available in Kubernetes 1.34
[DOC: [Kubernetes v1.34: DRA has graduated to GA](https://kubernetes.io/blog/2025/09/01/kubernetes-v1-34-dra-updates/)],
and the Kubernetes documentation lists the feature as stable
[DOC: [Dynamic Resource Allocation](https://kubernetes.io/docs/concepts/scheduling-eviction/dynamic-resource-allocation/)].

```mermaid
flowchart TB
    DRV["NVIDIA DRA driver<br/>on each GPU worker"] -->|"publishes"| RS["ResourceSlices<br/>GPUs and attributes"]
    U["Pod + ResourceClaim<br/>'one gpu.nvidia.com device'"] --> SCH["Kubernetes scheduler"]
    RS --> SCH
    SCH -->|"allocates"| G["A matching GPU<br/>on a worker"]
```

## The NVIDIA DRA driver

In GPU Operator 26.7, NVIDIA presents its DRA driver as "a more recent alternative" to its device plugin. A cluster
uses one or the other, not both. The driver needs Kubernetes 1.34.2 or later. Allocation of full GPUs and of
preconfigured MIG devices is generally available; creating MIG devices on demand, time-slicing settings and some
others are alpha and off by default. The driver creates device classes such as `gpu.nvidia.com` and `mig.nvidia.com`
[DOC: [DRA Driver for NVIDIA GPUs, GPU Operator 26.7](https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/26.7/dra-intro-install.html)].

## Worked example: a claim for one GPU

```yaml
apiVersion: resource.k8s.io/v1
kind: ResourceClaimTemplate
metadata:
  name: one-gpu
spec:
  spec:
    devices:
      requests:
        - name: gpu
          exactly:
            deviceClassName: gpu.nvidia.com
---
apiVersion: v1
kind: Pod
metadata:
  name: vllm
spec:
  resourceClaims:
    - name: gpu
      resourceClaimTemplateName: one-gpu
  containers:
    - name: vllm
      image: vllm/vllm-openai:v0.34.0
      args: ["--model", "Qwen/Qwen3-8B"]
      resources:
        claims:
          - name: gpu
```

Line by line: the template asks for one device of the class `gpu.nvidia.com`; each pod that names the template gets
its own claim; the container lists the claim instead of `nvidia.com/gpu: 1`. A real claim would add a selector on the
attributes the driver publishes (the GPU model, its memory); their names are in the driver's documentation.

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. This manifest is an illustration of the API shape: applying
> it has not been done by the maintainers.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## How it fits with OpenStack

Two schedulers, two questions, as with the device plugin ([Kubernetes for AI](kubernetes-for-ai.md)):

1. **Nova** decides which compute host gives a GPU (passthrough or vGPU) to each worker instance, through flavors and
   Placement ([Scheduling and capacity](../gpus/scheduling.md)).
2. **Kubernetes with DRA** decides which pod uses which GPU inside the workers.

DRA makes the second step richer; it cannot create a GPU that Nova did not give. Keep GPU workers in their own node
groups, one flavor per kind of GPU, so that the attributes DRA sees match what Nova placed.

## Common mistakes

- **Running the device plugin and the DRA driver together.** NVIDIA's GPU Operator uses one or the other.
- **Expecting DRA to fix a Pending pod when no worker has a GPU.** The missing GPU is a missing instance: add a GPU
  worker through Nova.
- **Turning on alpha features on production.** Dynamic MIG and time-slicing settings are alpha in the driver read here.

## Check yourself

??? question "A cluster has workers with an A100 of 80 GB and workers with an L40S of 48 GB. A pod must get an 80 GB GPU. Why is `nvidia.com/gpu: 1` not enough, and what does DRA change?"

    `nvidia.com/gpu: 1` is a number: any GPU satisfies it, so the pod may land on an L40S unless operators add node
    labels and selectors by hand. A DRA claim describes the device it needs (its model, its memory), and the
    scheduler picks a node whose GPU matches.

??? question "On OpenStack, who decides which physical GPU a Kubernetes worker gets?"

    Nova, with Placement and the worker's flavor. DRA only chooses among the GPUs the worker already has.

??? question "Which object does the driver publish to describe a node's GPUs?"

    A ResourceSlice.

## Go further

- [DRA Driver for NVIDIA GPUs](https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/26.7/dra-intro-install.html),
  [Dynamic Resource Allocation in Kubernetes](https://kubernetes.io/docs/concepts/scheduling-eviction/dynamic-resource-allocation/).
- Next page: [Distributed inference](distributed-inference.md).
