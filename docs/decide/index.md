---
title: "For decision makers"
description: "A short entry for managers and architects who must decide whether and how to run AI on their own OpenStack cloud: five questions with their short answers, how to choose between a pilot, a purchase and waiting, and what a pilot looks like."
tags: [decision, enterprise, sovereignty, cost, governance]
---

# For decision makers

This page is for the person who must decide, not configure: should we run AI on our own cloud, for what, and at what
cost? It gives the short answers here, and points to the pages that explain each one.

> [!NOTE]
> **In one minute**
>
> - Many companies are bringing AI back to private clouds, for **data control**, **sovereignty** and **predictable
>   costs** ([Private and sovereign AI on OpenStack](private-and-sovereign-ai.md)).
> - OpenStack gives you the GPUs, the isolation between teams and the data on site. You still need **models you are
>   allowed to run**, **skills**, and **enough users** to keep the GPUs busy.
> - Answer five questions, in order, then choose: **pilot, buy, or wait**.

## Six words to know first

| Word | In one line |
|---|---|
| **Model** | The trained program that answers; for your teams, a large file that must sit in GPU memory. |
| **Inference** | Using a model to answer requests, all day. It is what most companies host; training a large model is rare. |
| **Token** | The piece of text a model reads and writes, a little shorter than a word. Usage, speed and cost are counted in tokens. |
| **Open-weight model** | A model you can download and run on your own servers. Its licence says what you may do with it. |
| **RAG** | The model answers from your own documents, found by a search at question time. No training is needed. |
| **Agent** | A model that can call tools (read a file, run a command) over several steps. What it is allowed to do is the main question. |

The [Glossary](../reference/glossary.md) has the others.

## Five questions, in order

| # | Question | The short answer | Where to read |
|---|---|---|---|
| 1 | **What for?** | Most companies start with an assistant that answers from their own documents (RAG). It needs inference only. Decide the use first: it decides everything below. | [Four uses, four infrastructures](../understand/four-uses.md) |
| 2 | **Which model, under which licence?** | An open-weight model, tested on your own tasks. A standard licence (Apache 2.0, MIT) leaves you free; a model licence has conditions to read before any customer use. | [Open weights and licences](../understand/open-weights-and-licences.md) |
| 3 | **How many GPUs?** | Count the requests in flight at the same moment, not the employees. In the site's worked example, a small model for a peak of 60 concurrent requests takes three 80 GB GPUs, one of them spare. Your figure comes from a pilot. | [Size an inference platform](../run/size-a-platform.md) |
| 4 | **What will it cost, and who pays?** | Yearly cost of the platform divided by the tokens it serves. Utilisation decides: in the worked example, the same server costs 0.78 € per million tokens when half busy and 3.90 € when one-tenth busy. A gateway counts usage per team. | [The business case on one page](business-case.md), [An AI gateway for many teams](../run/ai-gateway.md) |
| 5 | **What can go wrong, and who is accountable?** | Keep records of who used which model version and when. Give AI agents read-only access. A named person decides every change. The classification of uses under the AI Act is a legal decision. | [Private and sovereign AI](private-and-sovereign-ai.md#regulation-what-the-infrastructure-must-keep), [Safety rules](../operators/safety-rules.md) |

The figures of rows 3 and 4 are assumptions of worked examples, not market data: replace them with your own.

## Pilot, buy, or wait

```mermaid
flowchart TB
    Q["Five questions answered"] --> U{"A defined use,<br/>and an owner for it?"}
    U -->|no| W["Wait:<br/>define the use first"]
    U -->|yes| M{"Measured on your own tasks<br/>and your own users?"}
    M -->|no| P["Pilot:<br/>a few GPU instances, a few weeks"]
    M -->|yes| G{"Model good enough,<br/>GPUs busy, team in place?"}
    G -->|yes| B["Buy:<br/>sized from the pilot's figures"]
    G -->|no| W2["Wait, or stay on the pilot's<br/>capacity and test again"]
    P --> M
%% narrow:
%% flowchart TB
%%     Q["Five questions<br/>answered"] --> U(["A defined use<br/>and an owner?"])
%%     U -->|no| W["Wait:<br/>define the<br/>use first"]
%%     U -->|yes| M(["Measured on<br/>your own tasks<br/>and users?"])
%%     M -->|no| P["Pilot:<br/>a few GPU<br/>instances,<br/>a few weeks"]
%%     M -->|yes| G(["Good enough,<br/>GPUs busy,<br/>team in place?"])
%%     G -->|yes| B["Buy:<br/>sized from<br/>the pilot's<br/>figures"]
%%     G -->|no| W2["Wait, or stay<br/>on the pilot<br/>and test again"]
%%     P --> M
```

| What you observe | Choose | Why |
|---|---|---|
| No use is defined, or nobody owns it | **Wait** | GPUs bought without a use stay idle, and an idle GPU costs the same as a busy one. |
| A use is defined, the data must stay with you, but quality and demand are unknown | **Pilot** | The figures that decide are measured, not computed. |
| The pilot shows a model good enough, steady usage and a team able to run it | **Buy** | Size the purchase from the measured figures, with spare capacity for failures and maintenance. |
| The pilot shows a model not good enough, or little usage | **Wait**, or keep the pilot's capacity | Models change fast: test again with the next generation before buying. |

## A pilot in practice

A pilot answers three questions that no calculation answers: is the model good enough on your tasks, how many requests
arrive at the same moment, and how busy the GPUs stay hour by hour.

| Part | What to plan |
|---|---|
| Scope | One use, one or two candidate models, a few GPU instances on a cloud you already have, or rented ones. |
| Duration | A few weeks: long enough to see a full cycle of your activity, including its busiest days. |
| People | One engineer who runs the platform, one owner of the use, and a group of real users. |
| What you measure | Quality on a fixed list of real tasks; answer speed that users accept; requests in flight at the peak; utilisation hour by hour; time spent operating it. |
| Exit criteria | Written **before** the start: the figures above which you buy, and those below which you stop. |

The site's method is the same everywhere: compute what can be computed, measure the rest, and keep spare capacity for
failures and maintenance. This section is advice on method, not a report of a pilot run by the maintainers.

## Check yourself

??? question "Which question comes before choosing a GPU?"

    What the AI is for: the use decides the model, and the model decides the GPU.

??? question "A use is defined and the data is sensitive, but nobody knows how many people will use it. Pilot, buy, or wait?"

    Pilot. The demand and the quality of the model on your tasks are measured, not computed; buying first risks idle
    GPUs.

??? question "What does OpenStack not give you by itself?"

    The models, the skills to run an AI platform, and enough usage to keep the GPUs busy.

## Go further

- Next page: [Private and sovereign AI on OpenStack](private-and-sovereign-ai.md).
- Then: [The business case on one page](business-case.md) and [What to ask your team](what-to-ask-your-team.md).
