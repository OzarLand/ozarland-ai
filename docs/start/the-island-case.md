---
title: "One case across the site: the island's assistant"
description: "The case that runs through OzarLand AI: an assistant for the 300 people who run the island's cloud, answered from the island's own runbooks. Its figures, the characters, and where each step works on it."
tags: [learning-path, worked-example, sizing]
---

# One case across the site: the island's assistant

> [!NOTE]
> **In one minute**
>
> - One case runs through the five steps: **an assistant for the 300 people who run the island's cloud,** which
>   answers from the island's own runbooks and stays on the island's own servers.
> - Each step answers one question about it: which model, how much memory, how the GPU reaches the instance, how many
>   GPUs, and what the assistant may do.
> - On the pages, a box that starts with **On the island** says where the case stands.

**Before you start.** Nothing. This page is background ([Conventions](conventions.md#background)): the island is
invented, and its figures are assumptions chosen to make the calculations easy to follow.

## The request

The island of OzarLand runs its own OpenStack cloud. One morning the council writes to the people of the library:

> We want an assistant for the 300 people who run the cloud. It must answer from our own runbooks, say where each
> answer comes from, and never send our documents outside the island. Tell us what it takes.

Nobody on the island has hosted AI before. The request is the same one many infrastructure teams receive, and the
five steps of this site answer it in order.

## The figures of the case

These figures are used again and again. When a page uses other numbers, it says so.

| What | Value | Where it comes from |
|---|---|---|
| People who use the assistant | 300 | The council's request |
| Requests in flight at the busiest moment | 60 | An assumption: one person in five at the same time |
| Text per request, question and documents included | up to 8,000 tokens | An assumption, set as a limit in the server |
| Model | 8 billion parameters, open weights, Apache 2.0 licence | [Open weights and licences](../understand/open-weights-and-licences.md) |
| Size of the weights in BF16 | 16 GB | [What a model is](../understand/what-is-a-model.md#worked-example-the-size-of-a-model) |
| GPUs of the island | 80 GB each | [Four GPUs, three generations](../hardware/gpu-generations.md) |
| Result of the sizing | 3 replicas of one GPU, on at least two hosts | [Size an inference platform](../run/size-a-platform.md#worked-example-the-islands-assistant) |

## Who works on it

The people of the island are the characters of [OzarLand](https://ozarland.com/). Each one carries one part of the
case.

| Character | Role on the island | Part of the case |
|---|---|---|
| **LUMO** | The guide, who learns with you | Asks the questions a newcomer asks |
| **Noor** | Keeps the inventory of resources | Counts memory, GPUs and capacity |
| **Kest** | Keeps the mechanisms of the citadel | Prepares the GPU hosts and their maintenance |
| **Jo** | Deploys the cloud with Kolla-Ansible | Writes the configuration of Nova |
| **Safa** | Keeps the volumes | Stores the models |
| **Linh** | Lays the networks | Links the servers when a job needs several |
| **Maë** | Keeps the register of identities | Gives each team its key and its quota |
| **Ren** | Officer of the watch | Watches the service and answers the alerts |
| **Ilyan** | Librarian of the source code | Checks licences and keeps the runbooks |
| **Davi** | Keeper of the lighthouse | Sets what the assistant may and may not do |

## The case, step by step

| Step | The question of the case | The answer the step gives | Page to read |
|---|---|---|---|
| [1. Understand AI](../understand/index.md) | Which model, and what will it do all day? | An open-weights model of 8 billion parameters, used for inference with retrieval (RAG): no training on the island | [Four uses, four infrastructures](../understand/four-uses.md) |
| [2. The hardware](../hardware/index.md) | Does it fit on one GPU? | 16 GB of weights, plus a KV cache that grows with every request in flight: one 80 GB GPU holds 20 requests easily, not 60 | [How much memory a model needs](../hardware/memory-a-model-needs.md) |
| [3. GPUs in OpenStack](../gpus/index.md) | How does an instance get a GPU? | A whole GPU per instance, by PCI passthrough, on hosts kept for GPU instances | [Choose for the context](../gpus/choosing.md) |
| [4. Run AI on OpenStack](../run/index.md) | How many GPUs, and what does a token cost? | Three replicas of one GPU; a cost per token that depends first on how busy they are | [Size an inference platform](../run/size-a-platform.md) |
| [5. AI for operators](../operators/index.md) | What may the assistant do on the cloud? | Read and explain, with citations; every change stays with a person | [Safety rules](../operators/safety-rules.md) |

Each step ends with a **recap** page that brings its answer together, and step 4's recap sizes the whole case from the
council's request to a cost per token.

## Check yourself

??? question "The council speaks of 300 people. Which figure of the case sizes the platform, and why not 300?"

    The 60 requests in flight at the busiest moment. Memory and speed depend on how many requests are served at the
    same time, not on how many people have an account.

??? question "The council wants the documents to stay on the island. Which two choices of the case follow from that?"

    A model with open weights, which the island can download and run on its own GPUs, and retrieval (RAG) on the
    island's own servers, so that neither the questions nor the runbooks leave.

??? question "The assistant is later opened to 600 people with the same habits. Which figure changes first, and which stays?"

    The peak doubles to about 120 requests in flight, so the number of replicas roughly doubles. The size of the
    weights stays 16 GB: it depends on the model, not on the users.

## Go further

- Start the path: [1. Understand AI](../understand/index.md).
- [How to learn with this site](how-to-learn.md): the parts of a page and three reading paths.
