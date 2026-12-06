---
title: "What to ask your team"
description: "Ten questions a decision maker asks the infrastructure and application teams before approving GPUs for AI on OpenStack, with what a good answer looks like and where the site explains it."
tags: [decision, governance, checklist, enterprise]
---

# What to ask your team

> [!NOTE]
> **In one minute**
>
> - Ten questions, to ask **before signing** a purchase of GPUs.
> - A good answer is a **figure with its source** (computed, or measured in a pilot), or a **name**.
> - "We will see later" on questions 1, 4, 7 or 10 is a reason to pilot first, not to buy.

**Before you start.** [For decision makers](index.md). This page is advice on method; it links to the pages that
explain each answer.

## The ten questions

| # | Ask | A good answer | A warning sign | Where the site explains it |
|---|---|---|---|---|
| 1 | What is it for, and who owns that use? | One use, one named owner | "Everything", or nobody | [Four uses](../understand/four-uses.md) |
| 2 | Which model, and may we use it this way? | A model name and version, its licence read for our case | "It is open, so it is fine" | [Open weights and licences](../understand/open-weights-and-licences.md) |
| 3 | Is it good enough on our own tasks? | Results on a fixed list of real tasks | A public ranking only | [For decision makers](index.md#a-pilot-in-practice) |
| 4 | How many requests arrive at the same moment at the peak? | A figure measured in a pilot | The number of employees | [Size an inference platform](../run/size-a-platform.md) |
| 5 | How many GPUs, and how many of them are spare? | A count per kind of GPU, with at least one spare copy of the service | No spare | [Size an inference platform](../run/size-a-platform.md#pass-3-replicas-and-spare) |
| 6 | Can our rooms power and cool them? | A written yes from the data centre | "We will check after the order" | [Four GPUs, three generations](../hardware/gpu-generations.md) |
| 7 | How busy will the GPUs be, and what is our break-even? | Utilisation measured hour by hour, compared with the break-even | 100 % assumed | [The business case on one page](business-case.md) |
| 8 | Who runs it at night, and what happens during maintenance? | An on-call team, and a plan where users barely notice a restart | "The GPUs never stop" | [Operate it](../run/operate-it.md) |
| 9 | What do we record, and where does the data stay? | Who used which model version and when; data and logs on our servers | No records, or prompts kept without a rule | [Private and sovereign AI](private-and-sovereign-ai.md) |
| 10 | What may AI agents do on our systems? | Read-only access, and a named person for every change | Administrator access "to save time" | [Safety rules](../operators/safety-rules.md) |

```mermaid
flowchart TB
    A["Questions 1 to 3<br/>the use and the model"] --> B["Questions 4 to 7<br/>size and cost"]
    B --> C["Questions 8 to 10<br/>operations and risk"]
    C --> D{"Every answer is a figure<br/>with its source, or a name?"}
    D -->|yes| OK["Ready to decide"]
    D -->|no| PIL["Pilot first: it gives<br/>the missing figures"]
```

## Reading the answers

- **Computed or measured?** Memory needs are computed. Demand, speed, utilisation and quality are measured. An answer
  to questions 3, 4 or 7 without a measurement is a guess.
- **Who said it?** Questions 2 and 9 need your legal team; question 6 needs the data centre; question 8 needs the
  people who will be on call.
- **What would change it?** A new model, a longer context or twice the users change the number of GPUs. Ask which
  input the answer is most sensitive to.

## Worked example: three answers out of ten

A team presents a request for eight GPUs.

1. To question 4 it answers "we have 2,000 employees". That is not a peak of concurrent requests: the figure is
   missing.
2. To question 7 it shows a cost per token computed at full use. The break-even is unknown.
3. To question 10 it answers "the agent has a read-only role, and the on-call lead approves changes". That is a good
   answer.

Two of the figures that decide are missing, and both are measured in a pilot: the request becomes a pilot on a few
GPU instances, with the two figures as exit criteria.

## Common mistakes

- **Accepting a count of users** where a count of concurrent requests is needed.
- **Approving the hardware and forgetting the people** who run it.
- **Asking these questions after the order.** Power, cooling and licences are the slowest to fix.

## Check yourself

??? question "Which answers must come from a measurement, not a calculation?"

    Quality on your tasks, concurrent requests at the peak, speed and utilisation (questions 3, 4 and 7).

??? question "A team answers question 5 with 'six GPUs, all in use'. What is missing?"

    Spare capacity: without it, the first failure or maintenance makes the service slow or unavailable.

??? question "Who must answer the question about the licence of the model?"

    The legal team, with the team that chose the model: the licence is read for your own case.

## Go further

- Back to [For decision makers](index.md), or start the path at [1. Understand AI](../understand/index.md).
