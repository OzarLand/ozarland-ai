---
title: "The cost of a token"
description: "Work out the cost per million tokens of a model served on your own OpenStack cloud: yearly cost of the servers, power, operations, measured throughput and, above all, utilisation."
tags: [cost, sizing, inference, gpu, tco]
---

# The cost of a token

> [!NOTE]
> **In one minute**
>
> - Cost per million tokens = **yearly cost of the platform** ÷ **millions of tokens served in a year**.
> - The yearly cost is mostly the servers (spread over their life), power and the people who run them.
> - The tokens served depend on a **measured throughput** and, above all, on **utilisation**: an idle GPU costs the same
>   as a busy one.

**Before you start.** [Size an inference platform](size-a-platform.md). The figures below are assumptions to replace
with your own quotes and measurements, not market prices.

## The formula

```
cost per million tokens = yearly cost ÷ (tokens per second × utilisation × seconds in a year ÷ 1,000,000)
```

| Part | Where it comes from |
|---|---|
| Yearly cost | Purchase price ÷ years of use, plus power, room, support contracts and the share of staff |
| Tokens per second | Measured on your model, your prompts and your GPUs, at the latency you promise ([Size an inference platform](size-a-platform.md)) |
| Utilisation | The share of the year the GPUs serve real traffic at that rate |

Count the tokens the GPUs produce, thinking tokens included ([Models that think](../understand/models-that-think.md)).

## Worked example: one eight-GPU server

> [!TIP]
> **On the island.** The council asks what a token costs. This example takes a full server of eight GPUs; the [recap
> of this step](recap.md) does the same calculation for the three GPUs of [the island's
> assistant](../start/the-island-case.md).

Assumptions, to replace with yours:

| Assumption | Value |
|---|---|
| Server price, spread over 4 years | 300,000 € → 75,000 € per year |
| Power drawn, with cooling | 10 kW, at 0.20 € per kWh → 10 × 8,760 h × 0.20 ≈ 17,500 € per year |
| Room, support, share of staff | 30,000 € per year |
| **Yearly cost** | **about 122,500 €** |
| Measured throughput of the server | 10,000 tokens per second |

Then:

1. Seconds in a year: 365 × 24 × 3,600 = 31,536,000.
2. At **50 % utilisation**: 10,000 × 0.5 × 31,536,000 ≈ 157,700 million tokens a year → 122,500 ÷ 157,700 ≈
   **0.78 € per million tokens**.
3. At **10 % utilisation**: 31,500 million tokens → about **3.90 € per million tokens**, five times more for the same
   servers.

```mermaid
xychart-beta
    title "Cost per million tokens (EUR), same server, by utilisation"
    x-axis ["10 %", "25 %", "50 %", "75 %"]
    y-axis "EUR" 0 --> 4.5
    bar [3.88, 1.55, 0.78, 0.52]
```

Compare the result with the price list of the hosted service you would otherwise use, for a model of the same quality,
and add what the price list does not show: where the data goes, and who controls the model version.

## What moves the number

- **Utilisation, first.** A platform sized for the peak of one team is idle most of the night. Sharing it between teams
  ([An AI gateway for many teams](ai-gateway.md)) and running batch work at night raise utilisation.
- **Throughput.** A smaller or MoE model ([Mixture of experts](../understand/mixture-of-experts.md)), 8- or 4-bit
  weights, and routing by KV cache ([Distributed inference](distributed-inference.md)) raise tokens per second, if
  quality holds.
- **Thinking.** Turning it off where it does not help divides the tokens per answer.
- **Life of the servers.** Four years is an assumption; a new GPU generation may make an older one uneconomic sooner
  ([Four GPUs, three generations](../hardware/gpu-generations.md)).

## Common mistakes

- **Using the vendor's peak throughput.** Measure with your model, prompts and latency target.
- **Assuming 100 % utilisation.** No shared platform runs flat out all year: use the utilisation measured during the
  pilot, hour by hour.
- **Forgetting people.** Running a GPU platform takes skills and on-call time: count them.

## Check yourself

??? question "The same servers go from 50 % to 25 % utilisation. What happens to the cost per million tokens?"

    It doubles: the yearly cost is the same, the tokens served are halved.

??? question "Why must thinking tokens be counted?"

    Because the GPUs produce them like any other token: they use the same time and capacity.

??? question "Where does the throughput figure of the formula come from?"

    From a measurement on your own model, prompts and GPUs, at the latency you promise users, not from a data sheet.

## Go further

- Next page: [Kubernetes for AI](kubernetes-for-ai.md).
