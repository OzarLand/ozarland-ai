---
title: "Distributed inference"
description: "When a model or its traffic outgrows one server: splitting prefill and decode, routing by KV cache, expert parallelism, llm-d on top of vLLM, and what it asks of the OpenStack network."
tags: [inference, vllm, llm-d, kubernetes, rdma, moe]
---

# Distributed inference

> [!NOTE]
> **In one minute**
>
> - One vLLM server per GPU instance is enough for most private clouds. **Distributed inference** is for models larger
>   than one server, or traffic that many replicas must share well.
> - Three techniques: **route by KV cache** (send a request where its prefix is cached), **split prefill and decode**
>   (two pools of servers), **expert parallelism** (spread an MoE model's experts over GPUs).
> - **llm-d** packages them on Kubernetes, on top of vLLM. The last two need a fast network between instances, which
>   on OpenStack means SR-IOV or bare metal.

**Before you start.** [Serve a model](serve-a-model.md), [Kubernetes for AI](kubernetes-for-ai.md) and
[Mixture of experts](../understand/mixture-of-experts.md).

## When one server per replica is no longer enough

| Situation | What breaks | Technique |
|---|---|---|
| Many replicas of the same model, long shared prompts (RAG, agents) | A plain load balancer sends a request to a replica that has not cached its prefix: the prefill is redone | Route by KV cache |
| Long prompts and steady answers on the same GPUs | A large prefill pauses the decode of other users: answers stutter | Split prefill and decode |
| An MoE model larger than one server | The weights do not fit | Expert parallelism across servers |

If none of these applies, stay with independent replicas behind a load balancer: it is simpler to run and to debug.

## Route by KV cache

Each vLLM replica keeps the KV cache of recent prompts (prefix caching,
[How much memory a model needs](../hardware/memory-a-model-needs.md#what-serving-software-does-to-these-numbers)).
An agent sends the same long context at every turn; a RAG application sends the same system prompt to everyone. A
router that knows which replica holds which prefix sends the request there, and the prefill is skipped. A round-robin
load balancer cannot know it. llm-d's gateway routes this way, by prefix cache and load
[DOC: [llm-d 1.0 announcement](https://newsroom.ibm.com/2026-10-20-llm-d-1-0-advances-open,-cost-efficient-ai-inference-for-production-scale)].
It needs no special network: it is the cheapest of the three techniques.

## Split prefill and decode

Prefill is limited by compute, decode by memory bandwidth
([How a large language model answers](../understand/how-an-llm-answers.md#two-phases-prefill-and-decode)). On one GPU,
they compete. **Disaggregated prefill** runs them in different vLLM instances: one pool reads prompts, the other
writes answers, and a connector moves the KV cache from the first to the second
[DOC: [vLLM disaggregated prefilling](https://docs.vllm.ai/en/latest/features/disagg_prefill/)].

```mermaid
flowchart TB
    U["Request"] --> GW["Router<br/>(llm-d gateway)"]
    GW --> PF["Prefill pool<br/>vLLM instances"]
    PF -->|"KV cache<br/>over a fast network"| DC["Decode pool<br/>vLLM instances"]
    DC --> U2["Answer, token by token"]
```

vLLM says plainly what it is for: tuning time to first token and time between tokens separately, and controlling tail
latency (the slowest answers, the ones a few users in a hundred get). It "does not improve throughput", and the feature is marked experimental
[DOC: [vLLM disaggregated prefilling](https://docs.vllm.ai/en/latest/features/disagg_prefill/)]. The KV cache of a long
prompt can weigh gigabytes; moving it between instances at every request needs a fast, low-latency network.

## Expert parallelism

An MoE model too large for one server is spread so that each GPU holds some of the experts. For each token, at each
layer, the token is sent to the GPUs of its chosen experts and the results come back
([Mixture of experts](../understand/mixture-of-experts.md#what-it-changes-on-a-cloud)). Across servers, this traffic
crosses the network many times per token. vLLM documents it as expert parallel deployment, with a section on
multi-node network configuration [DOC: [vLLM expert parallel deployment](https://docs.vllm.ai/en/latest/serving/expert_parallel_deployment/)].

## llm-d: the three techniques on Kubernetes

llm-d is an open source stack for distributed inference on Kubernetes, started in 2025 by Red Hat, IBM, Google Cloud,
CoreWeave and NVIDIA and governed by the Cloud Native Computing Foundation. Version 1.0 was announced on 20 October
2026, with prefill and decode split, routing by prefix cache and load, KV cache offloading, multi-tenant quality of
service and wide expert parallelism; it works with vLLM and SGLang
[DOC: [llm-d 1.0 announcement](https://newsroom.ibm.com/2026-10-20-llm-d-1-0-advances-open,-cost-efficient-ai-inference-for-production-scale)].
It does not replace vLLM: it coordinates many vLLM instances.

## What it asks of OpenStack

| Technique | Network between instances | On OpenStack |
|---|---|---|
| Route by KV cache | Ordinary | Any tenant network; the router is a pod or an instance |
| Split prefill and decode | Fast, low latency, often RDMA | SR-IOV ports or bare metal, as for training ([Train across servers](train-across-servers.md)) |
| Expert parallelism across servers | Fast, RDMA | Same as training: SR-IOV, InfiniBand or RoCE, or Ironic bare metal |

The design of a training network applies to distributed inference: the instances that exchange KV caches or expert
traffic need the same fast ports and the same placement care.

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. The tested network setups are listed by each project;
> running them on OpenStack instances has not been done by the maintainers.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Common mistakes

- **Starting with the most complex setup.** Begin with replicas and prefix-aware routing; split prefill and decode only
  when latency targets require it.
- **Expecting more throughput from the split.** vLLM states it does not improve throughput; it controls latency.
- **Forgetting the network.** A prefill pool and a decode pool on ordinary virtual networks spend their time moving KV
  caches.

## Check yourself

??? question "The island's assistant runs three replicas of an 8B model, one GPU each, and every question starts with the same long instructions. Which of the three techniques could help, and which are not needed?"

    Routing by KV cache could help: a request goes to a replica that already holds its prefix, and the prefill is
    skipped. It needs no special network. Splitting prefill and decode, and expert parallelism, are for models
    larger than one server or for much heavier traffic: not needed here. Independent replicas behind a load
    balancer remain a sound choice.

??? question "What moves between the prefill pool and the decode pool?"

    The KV cache of each request, built by prefill and needed by decode.

??? question "What does llm-d add to vLLM?"

    Coordination of many vLLM instances on Kubernetes: cache-aware routing, prefill and decode split, expert
    parallelism, quality of service between tenants.

## Go further

- [llm-d 1.0 announcement](https://newsroom.ibm.com/2026-10-20-llm-d-1-0-advances-open,-cost-efficient-ai-inference-for-production-scale),
  [vLLM disaggregated prefilling](https://docs.vllm.ai/en/latest/features/disagg_prefill/).
- Next page: [Train across servers](train-across-servers.md).
