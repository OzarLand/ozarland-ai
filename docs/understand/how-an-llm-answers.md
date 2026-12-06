---
title: "How a large language model answers"
description: "Tokens, next-token prediction, the context window, prefill and decode, and why each answer costs GPU memory and memory bandwidth."
tags: [llm, tokens, context-window, inference]
---

# How a large language model answers

> [!NOTE]
> **In one minute**
>
> - A large language model (LLM) writes its answer **one token at a time**: it predicts the next piece of text, adds
>   it, and starts again.
> - To write each token, the GPU reads the model's **active weights** once: all of them for a classic (dense) model,
>   only a share for a mixture-of-experts model. That is why serving is limited by how fast GPU memory can be read.
> - Some models **think before they answer**: they write many hidden tokens first, which costs time and memory.
> - The model keeps a memory of the conversation, the **KV cache**, that grows with every token and takes GPU memory.

**Before you start.** [What a model is](what-is-a-model.md). This page is background
([Conventions](../start/conventions.md#background)).

## Tokens: the pieces of text

A model does not read letters or words. It reads **tokens**: pieces of text from a fixed vocabulary of tens of
thousands of entries. A common word is often one token; a rare word is cut into several. In English, a token is on
average a little shorter than a word, so 1,000 words make roughly 1,300 tokens. The exact count depends on the model.

Everything is counted in tokens: the size of a question, the length of an answer, the speed of a server
(**tokens per second**) and often the price of a hosted service.

## One token at a time

An LLM is trained to do one thing: given a text, give the probability of every possible next token. To write an
answer, the serving software repeats a loop:

1. Give the model the text so far.
2. The model returns the probabilities of the next token.
3. Pick one token (the most likely, or one drawn at random among the likely ones).
4. Append it to the text, and go back to step 1, until the model produces an "end" token or a length limit is reached.

An answer of 500 tokens is 500 turns of this loop. Each turn runs the model once.

```mermaid
flowchart LR
    TXT["Text so far<br/>prompt + tokens already written"] --> MOD["Run the model once"]
    MOD --> PROB["Probability of<br/>every possible next token"]
    PROB --> PICK["Pick one token"]
    PICK --> END{"End token<br/>or length limit?"}
    END -->|no| APP["Append it to the text"]
    APP --> TXT
    END -->|yes| ANS["The answer"]
```

## Two phases: prefill and decode

Serving software splits the work in two phases, and they stress the GPU differently:

| Phase | What happens | What limits it |
|---|---|---|
| **Prefill** | The model reads the whole prompt (the question, the documents given, the conversation so far) in one pass, all tokens in parallel. | Compute: many operations on many tokens at once. |
| **Decode** | The model writes the answer, one token per turn of the loop. | Memory bandwidth: each turn reads all the active weights to produce a single token. |

This is why users see a short wait before the first word (prefill, the **time to first token**), then words arriving
at a steady pace (decode, **tokens per second**).

```mermaid
sequenceDiagram
    participant U as User
    participant S as Serving software
    participant G as GPU
    U->>S: prompt of 2,000 tokens
    S->>G: prefill: all 2,000 tokens in one pass
    G-->>S: first token
    S-->>U: first word (time to first token)
    loop one pass per token
        S->>G: decode: read the active weights, write one token
        G-->>S: next token
        S-->>U: next word
    end
```

## Worked example: why bandwidth sets the speed

During decode, for one user alone, each token requires reading every active weight once. So a rough upper limit is:

```
tokens per second ≈ memory bandwidth ÷ size of the active weights
```

| Weights | GPU memory bandwidth | Upper limit for one user |
|---|---|---|
| 16 GB (8B model, BF16) | 3,350 GB/s | about 210 tokens per second |
| 140 GB (70B model, BF16) | 3,350 GB/s per GPU, model spread over 2 GPUs | about 48 tokens per second |

3,350 GB/s is the memory bandwidth NVIDIA gives for the H100 SXM [DOC: [NVIDIA H100](https://www.nvidia.com/en-us/data-center/h100/)].
Real servers reach less than this limit, but the order of magnitude holds. Serving software raises the **total**
throughput by processing many users' tokens in the same pass (batching): the weights are read once for all of them.

## Dense models and mixture-of-experts models

In a **dense** model, every weight takes part in every token: the two rows above are dense models. Most large open
models published in 2025 and 2026 are instead **mixture-of-experts** (MoE) models. Each of their layers holds many
blocks of weights, the *experts*, and a small router picks a few of them for each token. Only those experts are read.

This splits the size of a model in two numbers, and each one sets something different:

| Number | What it sets |
|---|---|
| **Total parameters** | GPU memory: every expert must be in memory, because the next token may need any of them |
| **Active parameters** | Decode speed: only the chosen experts are read for a token |

For example, OpenAI's gpt-oss-120b has 117 billion parameters, of which 5.1 billion are active for each token
[DOC: [gpt-oss-120b model card](https://huggingface.co/openai/gpt-oss-120b)]. It needs the memory of a 117B model,
but decodes at about the speed of a 5B one. [Mixture of experts](mixture-of-experts.md) explains it in detail.

## The context window and the KV cache

The **context window** is the maximum number of tokens the model can take into account at once: prompt plus answer.
Recent models accept tens of thousands to hundreds of thousands of tokens.

To avoid recomputing the whole conversation at every turn of the loop, the model keeps intermediate results for every
token already processed: the **KV cache** (keys and values of its attention layers). It grows by a fixed amount per
token, for every user being served. A long context, or many users at once, can need more GPU memory for the KV cache
than for the weights themselves ([How much memory a model needs](../hardware/memory-a-model-needs.md)).

## Models that think before they answer

Some models, called **reasoning** or *thinking* models, are trained to write a chain of intermediate steps before the
answer: they work the problem out in text, then answer. Those steps are ordinary tokens, produced by the same decode
loop. The application often hides them, but the GPU produces every one.

For the infrastructure, thinking changes three numbers: the user waits longer before the answer starts, the KV cache
holds the thinking tokens too, and a GPU serves fewer answers per hour. A short answer can follow thousands of
thinking tokens. Many models let the application turn thinking on or off for each request: the Qwen3 models, for
example, think by default and can be told not to [DOC: [Qwen3-8B model card](https://huggingface.co/Qwen/Qwen3-8B)].
[Models that think](models-that-think.md) shows what it costs.

## Picking a token: why the same question gets different answers

Step 3 of the loop, "pick one token", is a choice the serving software makes, with settings the application sends
with each request:

| Setting | What it does | Effect |
|---|---|---|
| Temperature | Sharpens or flattens the probabilities before picking | 0 always takes the most likely token: the same answer every time. Higher values give more varied answers |
| Top-p (nucleus) | Picks only among the most likely tokens whose probabilities add up to p | Cuts off unlikely tokens, even at a high temperature |
| Maximum tokens | Stops the loop after a number of tokens | Caps the length, the time and the cost of an answer |

For operations work (explaining a log, writing a runbook), applications usually ask for a low temperature: the same
question then gives the same answer, which is easier to check.

## Batching, seen from the GPU

During decode, one user alone leaves most of the GPU's compute idle: the GPU waits for the weights to arrive from
memory. Serving software therefore runs the next token of **many requests in the same pass**: the weights are read
once, and used for all of them. Requests join and leave the batch at every turn of the loop (*continuous batching*),
so a short answer does not wait for a long one to finish.

The price is memory: each request in the batch has its own KV cache. The number of requests a GPU can serve at once is
set by the memory left after the weights, which is why step 2 computes both.

## Common mistakes

- **"A faster GPU means faster answers."** For one user, decode speed depends mostly on memory bandwidth, not on the
  compute figure in the GPU's marketing.
- **"The context window is free."** Every token in the context uses KV cache memory while the request runs. A
  128,000-token context per user limits how many users a GPU can serve.
- **"The model remembers yesterday's conversation."** It only sees what is in its context window now. Any "memory"
  between sessions is the application putting old text back into the prompt.

## Check yourself

??? question "An answer is 300 tokens long. How many times does the model run?"

    About 300 times in the decode phase, once per generated token, after one prefill pass over the prompt.

??? question "Why is decode limited by memory bandwidth rather than compute?"

    Because producing one token for one user needs to read every active weight, but does little arithmetic with each
    one. The GPU spends its time waiting for memory.

??? question "What grows in GPU memory as a conversation gets longer?"

    The KV cache: a fixed amount per token in the context, per user being served.

## Go further

- Next page: [Mixture of experts](mixture-of-experts.md).
- The numbers behind this page: [How much memory a model needs](../hardware/memory-a-model-needs.md).
