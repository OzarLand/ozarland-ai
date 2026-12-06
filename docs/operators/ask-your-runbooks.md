---
title: "Ask your own runbooks"
description: "Retrieval-augmented generation (RAG) over an operations team's runbooks, explained step by step: chunks, embeddings, search, the prompt, citations, and what keeps answers honest."
tags: [rag, embeddings, runbooks, search, llm]
---

# Ask your own runbooks

> [!NOTE]
> **In one minute**
>
> - A model does not know **your** runbooks. **Retrieval** finds the right passages and puts them in front of the
>   model with the question: that is RAG.
> - Four steps: cut the documents into **chunks**, turn each chunk into an **embedding**, **search** the closest
>   chunks for each question, **answer from them with citations**.
> - The answer is only as good as the runbooks: an outdated runbook gives a confident outdated answer.

**Before you start.** [Four uses of AI](../understand/four-uses.md) and the glossary entries
[Embedding](../reference/glossary.md#models) and [RAG](../reference/glossary.md#models). This page is background
([Conventions](../start/conventions.md#background)).

## Why not just ask the model

A model learned from public text up to a date. It does not know your hostnames, your network layout, your runbook
for a failed Galera node, or the decision you took last month. Asked anyway, it answers with something plausible.
RAG gives it the text to answer from, and lets you check where each answer came from.

## The four steps

```mermaid
flowchart TB
    subgraph Once["Once, and at every runbook change"]
        RB["Runbooks"] --> C["1. Chunks<br/>title, status, date kept"]
        C --> E["2. Embeddings"]
        E --> IX[("Index")]
    end
    subgraph Each["At every question"]
        Q["Question"] --> QE["Embedding of<br/>the question"]
        QE --> S["3. Search<br/>vectors + keywords"]
        IX --> S
        S --> TOP["Closest chunks"]
        TOP --> P["4. Prompt<br/>rules + chunks + question"]
        Q --> P
        P --> M["Model"]
        M --> A["Answer<br/>with citations"]
    end
```

1. **Chunks.** Cut each runbook into passages of a few hundred words, along its headings, keeping the title, the
   status and the date with each passage.
2. **Embeddings.** An embedding model turns each chunk into a vector of numbers; chunks about the same thing get
   close vectors. Store them in an index (a vector database, or a search engine that supports vectors).
3. **Search.** The question becomes a vector too; the index returns the closest chunks. Many teams combine this with
   plain keyword search, which is better for error codes and command names.
4. **Answer.** The prompt gives the model rules ("answer only from the passages; cite them; say when they do not
   answer"), the chunks and the question.

## What keeps answers honest

| Measure | Why |
|---|---|
| Citations to the runbook and section | The reader opens the source before acting |
| "Not in the runbooks" is an allowed answer | Better than an invented procedure |
| Status and date in each chunk | An unvalidated or old runbook is visible as such |
| Re-index at every change | Old versions must leave the index |
| The safety rules of the previous page | Retrieval does not make a state-changing step safe |

The OzarLand runbooks carry a status and a validation tag on each procedure; keep them in the chunks so the answer can
show them ([Skills and agents](skills-and-agents.md#what-the-validation-status-says)).

## Where to run it

The embedding model and the language model can run on your own GPU instances (step 4): an inference server that
offers `/v1/embeddings` and `/v1/chat/completions`, such as vLLM, serves both kinds of model
([Serve a model](../run/serve-a-model.md)). The index can live on an ordinary instance. Nothing leaves your cloud.

## Worked example: "How do we recover a Galera node that is non-Primary?"

> [!TIP]
> **On the island.** This is the council's request itself ([the island's case](../start/the-island-case.md)): an
> answer from the island's runbooks, which Ilyan keeps, with its sources.

1. Search returns three chunks: the Galera recovery runbook (section "Decide: single node or cluster"), its
   "Must not do" list, and a post-mortem from last year.
2. The prompt asks for an answer from these passages only, with citations.
3. The answer lists the read-only checks first, cites the runbook sections, quotes its status ("Draft, not yet
   validated"), and names who decides a bootstrap.
4. The engineer opens the cited sections and follows the runbook, not the summary.

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. Building and measuring such a system on your runbooks has
> not been done by the maintainers.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Common mistakes

- **Indexing everything, old and new.** Contradicting versions give contradicting answers.
- **No citations.** Nobody can check the answer before acting.
- **Treating RAG as validation.** It finds text; it does not test procedures.

## Check yourself

??? question "Ren asks the island's assistant how to rotate Fernet keys. The island has no runbook on it. What should a well-built assistant answer?"

    That the passages it found do not answer the question. The prompt asks for an answer from the retrieved
    passages only, with citations: without a passage to cite, there is nothing to claim. An answer from the
    model's general memory, presented as the island's procedure, would be the failure retrieval is there to
    prevent.

??? question "Why combine keyword search with embeddings?"

    Error codes and command names match better by exact words than by meaning.

??? question "What must happen when a runbook changes?"

    Re-index it, so the old version leaves the index.

## Go further

- Next: [Recap of step 5](recap.md), the last page of the path.
- The academy's [Operator skills](https://academy.ozarland.com/skills/).
