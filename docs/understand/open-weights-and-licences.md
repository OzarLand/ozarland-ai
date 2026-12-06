---
title: "Open weights and licences"
description: "What 'open' means for an AI model: downloadable weights, open-weight licences and the OSI Open Source AI Definition, and what to check in a model's licence before hosting it for users."
tags: [licences, open-weights, open-source, models, governance]
---

# Open weights and licences

> [!NOTE]
> **In one minute**
>
> - An **open-weight** model is one whose weights you can download and run on your own GPUs. That does not make it
>   open source.
> - Licences differ a lot: some are standard open source licences (Apache 2.0, MIT), others are **model licences**
>   with conditions on users, uses or size of company.
> - Read the licence **before** a model reaches users: changing models later means re-testing every application.

**Before you start.** [What a model is](what-is-a-model.md). This page is not legal advice: your legal team decides.

## Three words that are often mixed up

| Word | What it means |
|---|---|
| **Open weights** | The weights can be downloaded. Nothing is said about the code, the data or the conditions of use. |
| **Open-weight licence** | The licence of those weights. It may be a standard open source licence or a licence written for the model. |
| **Open source AI** | The Open Source Initiative's definition, version 1.0 (October 2024): the freedoms to use, study, modify and share the system, with the weights, the code to train and run it, and enough information about the training data to build an equivalent system [DOC: [OSI Open Source AI Definition 1.0](https://opensource.org/ai/open-source-ai-definition)]. |

Many models called "open" are open-weight models whose training data is not described well enough to meet the OSI
definition. For hosting, the question that matters first is the licence of the weights.

## Examples of licences

| Model | Licence | Note |
|---|---|---|
| gpt-oss-120b, gpt-oss-20b | Apache 2.0 | A standard, permissive open source licence [DOC: [gpt-oss-120b](https://huggingface.co/openai/gpt-oss-120b)] |
| Qwen3-8B | Apache 2.0 | The example model of [Serve a model](../run/serve-a-model.md) [DOC: [Qwen3-8B](https://huggingface.co/Qwen/Qwen3-8B)] |
| Llama 4 Scout | Llama 4 Community License | A model licence: an acceptable use policy applies, and a licensee above 700 million monthly active users must request a licence from Meta [DOC: [Llama 4 Scout](https://huggingface.co/meta-llama/Llama-4-Scout-17B-16E-Instruct)] |

The licence of each model is on its model card. Read the version you download: a new release of the same family can
change licence.

## What to check before hosting a model

1. **Commercial use.** Allowed, and under which conditions.
2. **Thresholds.** Limits on users, revenue or company size.
3. **Acceptable use.** A list of forbidden uses that you must pass on to your users.
4. **Attribution and naming.** Notices to keep; rules for naming a fine-tuned version.
5. **Derivatives.** Whether a fine-tuned model inherits the licence, and whether you may share it.
6. **Where the weights come from.** The official repository of the publisher, a checksum, and a safe file format
   (`safetensors` rather than formats that can run code when loaded).

```mermaid
flowchart TB
    M["Candidate model"] --> L{"Licence read<br/>and approved?"}
    L -->|no| X["Do not host"]
    L -->|yes| S{"Weights from the official<br/>source, verified?"}
    S -->|no| X
    S -->|yes| T["Test on your own tasks"]
    T --> C["Add to the model catalogue<br/>with licence and version"]
```

## Worked example: an internal assistant for operators

> [!TIP]
> **On the island.** Ilyan, the librarian, does this check for [the island's assistant](../start/the-island-case.md)
> before anyone downloads a model: it will serve the island first, and perhaps the neighbouring islands later.

A team wants a model for an internal assistant, used by 300 people, that may later be offered to customers.

1. **Shortlist** models that fit the GPUs ([How much memory a model needs](../hardware/memory-a-model-needs.md)).
2. **Licence first:** an Apache 2.0 model can be served to customers without asking anyone; a model licence needs its
   conditions read for the customer case too, not only the internal one.
3. **Record** the licence, the version and the checksum in the model catalogue
   ([Store models and data](../run/store-models-and-data.md)), so that the next audit finds them.

## Common mistakes

- **"It is on Hugging Face, so it is open source."** Downloadable is not the same as open source; read the licence.
- **Checking the licence for the pilot only.** The customer offer a year later may fall under other clauses.
- **Loading weights from an unofficial copy.** Use the publisher's repository and a verified checksum.

## Check yourself

??? question "What does 'open weights' guarantee, and what not?"

    That the weights can be downloaded. Not the conditions of use, nor the code or the training data.

??? question "Which three elements does the OSI Open Source AI Definition ask to be available?"

    Information about the training data, the code to train and run the system, and the parameters (weights).

??? question "The island wants to offer its assistant to the neighbouring islands, for a fee. Its model is under Apache 2.0. May it? And with a model whose licence allows non-commercial use only?"

    With Apache 2.0, yes: the licence allows commercial use, and serving the model to others. With a licence limited
    to non-commercial use, no: the island would need another model, or an agreement with the publisher. This is
    why the licence and the version of each model are recorded in the catalogue: the question comes back each time
    the use changes.

## Go further

- [OSI Open Source AI Definition 1.0](https://opensource.org/ai/open-source-ai-definition).
- Next: [Recap of step 1](recap.md), then [2. The hardware](../hardware/index.md).
