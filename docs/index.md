---
title: "Learn AI, then run it on OpenStack"
description: "Learn AI from zero, then run it on OpenStack: models, GPUs, Nova and Kolla-Ansible, serving and operating AI workloads, and AI that helps operators."
tags: [ai, llm, gpu, openstack, learning-path]
---

# Learn AI, then run it on OpenStack

<div class="oz-home" markdown>
<div markdown>

OzarLand AI is a learning path for people who run infrastructure. It starts from zero (what a model is, why it
needs a GPU) and ends where an OpenStack operator works every day: giving GPUs to instances, serving models on a
private cloud, and using AI assistants safely on production.

It is a subject of the last stage, [Advanced](https://ozarland.com/advanced/), of the path of OzarLand. The stages before
it teach how to deploy and operate OpenStack itself.

</div>
<figure class="oz-scene"><img src="assets/images/scenes/network.webp" width="1600" height="900" alt="Dozens of operators at their desks in the dark, seen from above and linked by lines of light."></figure>
</div>

> [!NOTE]
> **In one minute**
>
> - **Five steps,** each building on the previous one: about seven hours of reading in all, or a
>   [short path](start/how-to-learn.md#three-reading-paths) of eight pages in an hour and a half.
> - **One page, one idea.** Every page opens with what you will understand, and closes with three questions to check
>   yourself ([How to learn with this site](start/how-to-learn.md)).
> - **Every claim is sourced.** A statement you could act on says where it comes from
>   ([Conventions](start/conventions.md)).
> - **Deciding rather than configuring?** Start with [For decision makers](decide/index.md): five questions, and
>   [private and sovereign AI on OpenStack](decide/private-and-sovereign-ai.md).
> - **Nothing was run on GPU hardware by the maintainers.** Pages say where a test is needed, and feedback from the
>   community is welcome.

## Where to start

| You are | Start here | Time |
|---|---|---|
| New to AI | [1. Understand AI](understand/index.md), then the steps in order | about seven hours, in several sittings |
| In a hurry | The [short path](start/how-to-learn.md#three-reading-paths): eight pages for the essentials | an hour and a half |
| An OpenStack operator | [3. GPUs in OpenStack](gpus/index.md), with the [Glossary](reference/glossary.md) open | under two hours |
| Deciding, not configuring | [For decision makers](decide/index.md) | half an hour |

Three pages help all along: [How to learn with this site](start/how-to-learn.md),
[the city case](start/the-city-case.md), which runs through every step, and
[Conventions](start/conventions.md), for the evidence labels and the versions.

## The whole picture

One question crosses every layer of this site, from the person who asks to the GPU that computes. Each step of the
path explains one part of that road.

```mermaid
flowchart TB
    S5["Step 5: AI for operators<br/>when the one who asks is an assistant"] -.-> U["A person asks a question"]
    subgraph S4["Step 4: run AI on OpenStack"]
        direction LR
        GW["Gateway<br/>a key and a quota<br/>per team"] --> SRV["Inference server<br/>answers many requests<br/>at once"]
    end
    subgraph S1["Step 1: understand AI"]
        M["The model<br/>its weights, read for every token"]
    end
    subgraph S3["Step 3: GPUs in OpenStack"]
        direction LR
        VM["GPU instance<br/>with its driver"] --> NOVA["Nova and Placement<br/>give a GPU<br/>to the instance"]
    end
    subgraph S2["Step 2: the hardware"]
        GPU["The physical GPU<br/>its memory and its bandwidth"]
    end
    U --> S4
    S4 --> S1
    S1 --> S3
    S3 --> S2
```

Read from the top: the request passes a gateway, reaches a server that holds the model, in an instance that OpenStack
gave a GPU to. Step 5 looks at the first box: what happens when the one who asks is an assistant working for the
operators.

## The learning path

<div class="grid cards" markdown>

- **[1. Understand AI](understand/index.md)**

    ---

    What a model is, how a large language model answers, mixture-of-experts and thinking models, and the four ways AI
    is used: training, fine-tuning, retrieval (RAG) and agents. Each one asks something different of the
    infrastructure.

- **[2. The hardware](hardware/index.md)**

    ---

    Why AI runs on GPUs, how much GPU memory a model needs, how GPUs are linked together, and the ways one GPU is
    shared: passthrough, vGPU, MIG, time-slicing.

- **[3. GPUs in OpenStack](gpus/index.md)**

    ---

    How a GPU reaches an instance through Nova: PCI passthrough, virtual GPUs, scheduling with Placement, Kolla-Ansible,
    live migration and maintenance, Cyborg.

- **[4. Run AI on OpenStack](run/index.md)**

    ---

    Serve a model in a GPU instance, size a platform for its users, run Kubernetes on GPU instances, distributed
    inference with llm-d, store models, train across servers, and operate it all.

- **[5. AI for operators](operators/index.md)**

    ---

    What AI assistants can and cannot do on a production cloud, the OzarLand operator skills, tools for agents with
    MCP, hidden instructions, safety rules, and how to ask questions of your own runbooks.

</div>

## Who it is for

- **Infrastructure and OpenStack engineers** who are asked to "host AI" and want to understand what they host.
- **Newcomers to AI** who prefer to learn it from the machine up rather than from the application down.
- **Architects** who must choose between sharing GPUs and dedicating them, between virtual machines and bare metal.
- **Decision makers** who must say whether to run AI on their own cloud, for what and at what cost
  ([For decision makers](decide/index.md)).

No mathematics is needed beyond multiplication: the numbers that matter for infrastructure (memory, bandwidth, how many
users per GPU) are worked out on the page.
