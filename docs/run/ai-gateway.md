---
title: "An AI gateway for many teams"
description: "One entry point in front of the models of a private cloud: a key per team, quotas in tokens, budgets, logs and routing between models, and how it fits with OpenStack projects."
tags: [inference, gateway, multi-tenancy, quotas, governance]
---

# An AI gateway for many teams

> [!NOTE]
> **In one minute**
>
> - When several teams share the models of a private cloud, put **one gateway** in front of them: a key per team,
>   **quotas in tokens**, budgets, logs, and a single address whatever model answers.
> - The inference server (vLLM) knows keys but not teams, quotas or costs. The gateway adds them.
> - Map the gateway's teams to your **OpenStack projects**, so that GPU quotas and token quotas tell the same story.

**Before you start.** [Serve a model](serve-a-model.md) and [Size an inference platform](size-a-platform.md).

## Why one gateway

Without a gateway, each team gets the address and a key of each vLLM server. Nobody knows who uses what, one team's
batch job can fill the GPUs for everybody, and changing a model means telling every team.

| Need | Without a gateway | With a gateway |
|---|---|---|
| Who used what | Server logs per model, no notion of team | Usage per key, per team, per model |
| Fair sharing | First come, first served | Limits in tokens or requests per minute, per team |
| Costs | Unknown | Spend per team, budgets that stop a runaway job |
| Changing a model | Every client changes its address | The gateway routes the same name to the new model |
| Logs for audits | Scattered | One place: who asked, which model, when |

```mermaid
flowchart LR
    T1["Team A<br/>key A"] --> GW["AI gateway<br/>keys, quotas, budgets, logs, routing"]
    T2["Team B<br/>key B"] --> GW
    GW --> M1["vLLM: chat model<br/>GPU instances"]
    GW --> M2["vLLM: embedding model"]
    GW --> M3["llm-d: large MoE model"]
%% narrow:
%% flowchart TB
%%     T1["Team A<br/>key A"] --> GW["AI gateway<br/>keys, quotas, budgets,<br/>logs, routing"]
%%     T2["Team B<br/>key B"] --> GW
%%     GW --> M1["vLLM:<br/>chat model<br/>GPU<br/>instances"]
%%     GW --> M2["vLLM:<br/>embedding<br/>model"]
%%     GW --> M3["llm-d:<br/>large MoE<br/>model"]
```

## What the inference server already does

vLLM accepts one or several API keys and refuses requests without one
[DOC: [vLLM quickstart](https://docs.vllm.ai/en/latest/getting_started/quickstart/)]. That protects a server; it does
not tell teams apart, count tokens per team or stop a team at a budget.

## What a gateway adds: an example

LiteLLM's proxy, an open source gateway with an OpenAI-compatible API, is one example. Its documentation describes
virtual keys generated per user or per team and limited to some models, spend tracked per key, user and team, budgets,
and limits in tokens and requests per minute; some features, such as key rotation, need its enterprise licence
[DOC: [LiteLLM virtual keys](https://docs.litellm.ai/docs/proxy/virtual_keys)]. Other gateways exist; compare them on
the needs of the table above, and on where their data and logs are kept.

The llm-d gateway of [Distributed inference](distributed-inference.md) works at another layer: it chooses which replica
of one model answers. A tenant gateway chooses whether a team may call a model at all, and counts it. A large platform
can have both, one behind the other.

## Fitting it with OpenStack

- **Teams are projects.** Create one gateway team per OpenStack project that uses the models; the same owners, the same
  names. GPU quotas in Nova and token quotas in the gateway then describe one tenant.
- **The gateway runs like any service.** Several instances behind Octavia, with TLS, its database backed up, its logs
  shipped ([Operate it](operate-it.md)).
- **Identity.** Connecting the gateway to Keystone is [NOT AVAILABLE: no source read documents it]; most gateways use
  their own keys, or single sign-on with the company's identity provider.

## Worked example: two teams, one GPU pool

> [!TIP]
> **On the island.** Maë keeps the register of identities. Team A is [the island's
> assistant](../start/the-island-case.md); a second team now wants the same GPUs for a batch at night.

A platform serves one chat model on four GPU instances. Team A runs an assistant for 300 people; team B runs a nightly
batch that summarises tickets.

1. Team A gets a key with a limit of tokens per minute sized for its peak, measured during the pilot.
2. Team B gets a key with a lower rate limit and a monthly budget: its batch takes longer but cannot starve team A.
3. Each month, the spend per team is reported with the GPU hours of the pool: the basis of
   [the cost of a token](cost-of-a-token.md) and of any charge-back.

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. Configuring a gateway this way has not been done by the
> maintainers.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Common mistakes

- **Handing out the vLLM keys directly.** No way to tell teams apart or to stop one.
- **Counting requests instead of tokens.** A request with a long context or thousands of thinking tokens
  ([Models that think](../understand/models-that-think.md)) costs much more than a short one.
- **Logging full prompts without a policy.** Prompts may hold personal or secret data: decide what is kept, for how
  long, and who may read it.

## Check yourself

??? question "What does a tenant gateway add to vLLM's own API keys?"

    Teams, quotas in tokens, budgets, spend tracking, one place for logs, and routing of a model name to a server.

??? question "In one night, team B sends 2,000 requests of 6,000 tokens each. In one day, team A sends 2,000 requests of 600 tokens each. Which team used the GPUs more, and what does it say about quotas?"

    Team B: 2,000 × 6,000 = 12 million tokens, against 1.2 million for team A. Ten times more work for the GPUs, for
    the same number of requests. A quota in requests would treat the two teams alike: count in tokens.

??? question "How do you keep gateway teams and OpenStack projects consistent?"

    One gateway team per OpenStack project, with the same owners and names, so GPU quotas and token quotas describe
    the same tenant.

## Go further

- [LiteLLM virtual keys](https://docs.litellm.ai/docs/proxy/virtual_keys).
- Next page: [The cost of a token](cost-of-a-token.md).
