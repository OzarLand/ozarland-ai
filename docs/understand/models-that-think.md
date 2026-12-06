---
title: "Models that think"
description: "Reasoning (thinking) models write intermediate steps before they answer: what that costs in time, KV cache memory and GPU capacity, and how to keep it under control."
tags: [llm, reasoning, inference, kv-cache, sizing]
---

# Models that think

> [!NOTE]
> **In one minute**
>
> - A **thinking** (reasoning) model writes its working-out as tokens before the answer. The user may never see them,
>   but the GPU produces every one.
> - Thinking multiplies the **decode time**, the **KV cache** per request and the **cost** per answer, often by ten or
>   more for a short answer.
> - Thinking is a setting, often per request: turn it on where it helps (hard diagnosis, planning) and off where it
>   does not (classification, short lookups).

**Before you start.** [How a large language model answers](how-an-llm-answers.md#models-that-think-before-they-answer).
This page is background ([Conventions](../start/conventions.md#background)), except the statements marked [DOC].

## What thinking is

A thinking model is trained to write intermediate steps first: restate the problem, try an approach, check it, then
answer. Those steps are ordinary tokens, written by the same decode loop as the answer. Serving software usually
returns them apart from the answer, or the application hides them. For the infrastructure, nothing is hidden: every
thinking token is a decode step, a slot of KV cache and a share of the GPU.

```mermaid
flowchart LR
    P["Prompt<br/>(prefill)"] --> TH["Thinking tokens<br/>often hidden from the user"]
    TH --> A["Answer tokens"]
    TH -. "decode time,<br/>KV cache" .-> G["GPU"]
    A -. "decode time,<br/>KV cache" .-> G
```

## Worked example: the cost of thinking

Take the 8B model of [How much memory a model needs](../hardware/memory-a-model-needs.md#the-kv-cache): 128 KiB of KV
cache per token, and an upper limit of about 210 tokens per second for one user on an H100
([How a large language model answers](how-an-llm-answers.md#worked-example-why-bandwidth-sets-the-speed)).
A question of 500 tokens, an answer of 300 tokens:

| | Without thinking | With 4,000 thinking tokens |
|---|---|---|
| Tokens written | 300 | 4,300 |
| Decode time for one user, at best | about 1.4 s | about 20 s |
| KV cache for the request (prompt included) | 800 × 128 KiB ≈ 0.1 GiB | 4,800 × 128 KiB ≈ 0.6 GiB |
| Requests the same KV memory can hold | 6 | 1 |

The thinking run costs about fourteen times the decode work of the plain one. On a shared GPU, it means fewer users
served at once and longer waits for everyone.

## Turning thinking on and off

Many models let the application choose. The Qwen3 models think by default and can be told not to, request by request
[DOC: [Qwen3-8B model card](https://huggingface.co/Qwen/Qwen3-8B)]. Other models offer levels of effort, or come in a
thinking and a non-thinking variant. Check the model card: the switch is a property of the model and of the serving
software, not of the GPU.

| Task | Thinking? | Why |
|---|---|---|
| Classify a ticket, extract fields from a log | Off | Short, well-defined answers; thinking adds cost, not quality |
| Answer from runbooks with RAG | Usually off, test both | The answer is in the passages given |
| Diagnose an incident from several logs, plan a change | On | Several steps to chain; thinking tends to help |
| An agent that calls tools over many turns | Per step | Plan with thinking, run simple steps without |

## What it changes for the platform

- **Size on tokens written, not on answers.** Measure the thinking tokens of your real prompts, and size the KV cache
  and the throughput with them ([Size an inference platform](../run/size-a-platform.md)).
- **Cap it.** A maximum number of tokens per request bounds the worst case; many applications also cap the thinking
  part.
- **Charge for it.** When several teams share a platform, count tokens written, thinking included, per team
  ([An AI gateway for many teams](../run/ai-gateway.md)).

## Common mistakes

- **"The answer is short, so the request is cheap."** A short answer may follow thousands of hidden tokens.
- **"Thinking always gives better answers."** For simple tasks it adds cost and delay without better results; test it on
  your own tasks.
- **"Hidden tokens are free because the user does not see them."** The GPU produced every one.

## Check yourself

??? question "Where do thinking tokens use GPU memory?"

    In the KV cache, like any other token of the request, for as long as the request runs.

??? question "A request writes 4,000 thinking tokens and a 300-token answer. How many decode steps does it take?"

    About 4,300: one per token written, thinking included.

??? question "Name a task where you would turn thinking off."

    A short, well-defined one: classifying tickets, extracting fields, a simple lookup.

## Go further

- Next page: [Open weights and licences](open-weights-and-licences.md).
