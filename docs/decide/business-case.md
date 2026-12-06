---
title: "The business case on one page"
description: "The cost of running AI on your own OpenStack cloud, for a decision maker: one formula, a worked example, the utilisation above which you are cheaper than a hosted service, and what a price list does not show."
tags: [decision, cost, tco, utilisation, enterprise]
---

# The business case on one page

> [!NOTE]
> **In one minute**
>
> - The cost of a private AI platform is almost **fixed**: servers, power, people. What changes is how many tokens it
>   serves.
> - So one number decides the business case: **utilisation**, the share of the year the GPUs serve real requests.
> - Compute the utilisation **above which you are cheaper** than the service you would otherwise buy, then check in a
>   pilot whether you reach it.

**Before you start.** [For decision makers](index.md). The figures below are assumptions to replace with your own
quotes and measurements, not market prices. The full calculation is in [The cost of a token](../run/cost-of-a-token.md).

## One formula

```text
cost per million tokens = yearly cost of the platform ÷ millions of tokens served in a year
```

| Part | What is in it | Who gives you the figure |
|---|---|---|
| Yearly cost | The servers spread over their years of use, power and cooling, the room, support, and the people who run it | Purchasing, the data centre, the infrastructure team |
| Tokens served | What the platform can produce per second, multiplied by the share of the year it is really used | A pilot: both figures are measured |

A token is a piece of text, a little shorter than a word. Hosted services price by the million tokens, which makes
the two sides comparable.

## Worked example: one server

One server with eight GPUs, with the assumptions of [The cost of a token](../run/cost-of-a-token.md#worked-example-one-eight-gpu-server):
about 122,500 € per year, all included, and 10,000 tokens per second when it is busy.

| Utilisation | Tokens served in a year | Cost per million tokens |
|---|---|---|
| 10 % | about 31,500 million | about 3.90 € |
| 25 % | about 78,800 million | about 1.55 € |
| 50 % | about 157,700 million | about 0.78 € |
| 75 % | about 236,500 million | about 0.52 € |

The server costs the same in every row. Only its use changes, and the cost per token is divided by more than seven.

## Your break-even utilisation

Take the price per million tokens of the service you would otherwise use, for a model of the same quality: call it P.
The utilisation above which your own platform is cheaper is:

```text
break-even utilisation = yearly cost ÷ (tokens per second × seconds in a year ÷ 1,000,000 × P)
```

With the example's server (seconds in a year: 31,536,000):

1. Tokens in a year at full use: 10,000 × 31,536,000 ÷ 1,000,000 = 315,360 million.
2. If P is 2 € per million tokens: 122,500 ÷ (315,360 × 2) ≈ 0.19. Above **19 % utilisation**, the server is
   cheaper.
3. If P is 0.50 €: 122,500 ÷ (315,360 × 0.5) ≈ 0.78. The server must be busy **78 % of the year**: hard to reach.

```mermaid
flowchart TB
    P["Price P of the service<br/>you would otherwise use"] --> BE["Break-even utilisation<br/>(computed)"]
    C["Yearly cost and measured<br/>tokens per second"] --> BE
    BE --> Q{"Does the pilot show<br/>utilisation above it?"}
    Q -->|yes| OWN["Own platform is cheaper<br/>per token"]
    Q -->|no| WHY{"Is cost the reason,<br/>or control of the data?"}
    WHY -->|"cost"| HOST["Do not buy for cost:<br/>share the platform more, or wait"]
    WHY -->|"control"| PAY["Buy knowing the price<br/>of control"]
```

P is an input you look up on the day you decide; the two values above are only there to show the calculation.

## What a price list does not show

- **Where the data goes.** Prompts and documents leave your network with a hosted service; on your cloud they do not
  ([Private and sovereign AI](private-and-sovereign-ai.md)).
- **Who controls the model version.** A hosted model can change or be withdrawn; on your cloud you choose when.
- **People.** A GPU platform needs engineers and on-call time. They are in the yearly cost above; make sure they are
  in yours.
- **The life of the servers.** Four years is an assumption; a new GPU generation can shorten it
  ([Four GPUs, three generations](../hardware/gpu-generations.md)).

## How to raise utilisation

- **Share one platform between teams,** instead of one set of GPUs per team
  ([An AI gateway for many teams](../run/ai-gateway.md)).
- **Run batch work at night,** on the GPUs that serve users by day.
- **Start small and add servers** when the measured utilisation asks for it.

## Common mistakes

- **Comparing at 100 % utilisation.** No shared platform runs flat out all year.
- **Comparing with a larger or smaller model.** Compare at the same quality on your tasks.
- **Deciding on cost alone when the reason is control.** Then the right question is what control is worth to you.

## Check yourself

??? question "Why does utilisation decide the business case?"

    Because the yearly cost is almost fixed: the more tokens the platform serves, the less each one costs.

??? question "With the example's server, the hosted price is 1 € per million tokens. What is the break-even utilisation?"

    122,500 ÷ (315,360 × 1) ≈ 0.39: the server must be used about 39 % of the year.

??? question "Name two things a price list does not show."

    Where the data goes, and who controls the model version; also the people needed and the life of the servers.

## Go further

- The full calculation: [The cost of a token](../run/cost-of-a-token.md).
- Next page: [What to ask your team](what-to-ask-your-team.md).
