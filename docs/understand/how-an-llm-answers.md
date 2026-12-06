---
title: "How a large language model answers"
description: "Tokens, next-token prediction, prefill and decode, memory bandwidth, attention and the KV cache: why each answer costs GPU memory and time."
tags: [llm, tokens, context-window, inference]
---

# How a large language model answers

> [!NOTE]
> **In one minute**
>
> - A large language model (LLM) writes its answer **one token at a time**: it predicts the next piece of text, adds
>   it, and starts again.
> - To write each token, the GPU reads the model's weights from its memory. How fast that memory can be read, the
>   **memory bandwidth**, sets the speed of the answer.
> - The model keeps a working memory of the conversation, the **KV cache**, that grows with every token and takes GPU
>   memory.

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
flowchart TB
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
| **Decode** | The model writes the answer, one token per turn of the loop. | Memory bandwidth: each turn reads the weights to produce a single token. |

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
        S->>G: decode: read the weights, write one token
        G-->>S: next token
        S-->>U: next word
    end
%% narrow:
%% sequenceDiagram
%%     participant U as User
%%     participant S as Server
%%     participant G as GPU
%%     U->>S: prompt of 2,000 tokens
%%     S->>G: prefill: all 2,000 tokens in one pass
%%     G-->>S: first token
%%     S-->>U: first word (time to first token)
%%     loop per token
%%         S->>G: decode: read the weights, write one token
%%         G-->>S: next token
%%         S-->>U: next word
%%     end
```

## Worked example: why bandwidth sets the speed

**Memory bandwidth** is the amount of data a GPU can read from its own memory each second, in gigabytes per second
(GB/s). Picture a pipe between the memory, where the weights are stored, and the cores, where the arithmetic is
done: bandwidth is the width of that pipe.

During decode, for one user alone, each token requires reading the weights once through that pipe. So a rough upper
limit is:

```
tokens per second ≈ memory bandwidth ÷ size of the weights read for one token
```

| Weights | GPU memory bandwidth | Upper limit for one user |
|---|---|---|
| 16 GB (8B model, BF16) | 3,350 GB/s | 3,350 ÷ 16 ≈ 210 tokens per second |
| 140 GB (70B model, BF16), spread over 2 GPUs | 2 × 3,350 GB/s | 6,700 ÷ 140 ≈ 48 tokens per second |

In the second row, each GPU reads its own half of the weights at the same time, so the two bandwidths add up. The
same rule is used on every page of this site.

3,350 GB/s is the memory bandwidth NVIDIA gives for the H100 SXM [DOC: [NVIDIA H100](https://www.nvidia.com/en-us/data-center/h100/)].
Real servers reach less than this limit, but the order of magnitude holds. To serve many users, the serving software
reads the weights once for all of them: that is batching, the subject of
[From one user to many](from-one-user-to-many.md).

## The context window and the KV cache

The **context window** is the maximum number of tokens the model can take into account at once: prompt plus answer.
Recent models accept tens of thousands to hundreds of thousands of tokens.

To choose the next token, the model must look back at the whole text. The mechanism that does it is called
**attention**: in each layer, the token being written compares itself with every earlier token and takes more from
the ones that matter for it. For that comparison, each earlier token leaves two small tables of numbers in each
layer, a **key** (what it can be matched on) and a **value** (what it gives when matched).

Recomputing those keys and values for the whole text at every turn of the loop would be far too slow. The model
keeps them: that is the **KV cache**. It grows by a fixed amount per token, for every user being served. A long
context, or many users at once, can need more GPU memory for the KV cache than for the weights themselves
([How much memory a model needs](../hardware/memory-a-model-needs.md)).

```mermaid
flowchart TB
    W["Weights<br/>fixed size, shared by all users"]
    K["KV cache<br/>grows with every token,<br/>one per request in flight"]
    W --> MEM["GPU memory"]
    K --> MEM
```

## Two refinements you will meet

Two kinds of model change the numbers of this page. Each has its own page; one sentence is enough for now.

- **Mixture-of-experts models** read only a share of their weights for each token: they need the memory of a large
  model and answer at the speed of a small one ([Mixture of experts](mixture-of-experts.md)).
- **Thinking models** write hidden working-out tokens before the answer: the user waits longer and the KV cache grows,
  even for a short answer ([Models that think](models-that-think.md)).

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

??? question "A model's weights take 35 GB on a GPU that reads its memory at 3,350 GB/s. What is the upper limit of its speed for one user?"

    3,350 ÷ 35 ≈ 96 tokens per second: each token needs the weights read once, and the memory cannot be read faster.

??? question "What grows in GPU memory as a conversation gets longer?"

    The KV cache: a fixed amount per token in the context, per user being served.

## Go further

- Next page: [From one user to many](from-one-user-to-many.md).
- The numbers behind this page: [How much memory a model needs](../hardware/memory-a-model-needs.md).
