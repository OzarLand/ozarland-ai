---
title: "Private and sovereign AI on OpenStack"
description: "Why companies run AI inference on private clouds, what OpenStack brings (data on site, isolation between teams, open source, open-weight models), what it does not, a reference architecture, and what the EU AI Act asks of the infrastructure."
tags: [sovereignty, private-cloud, enterprise, architecture, ai-act]
---

# Private and sovereign AI on OpenStack

> [!NOTE]
> **In one minute**
>
> - **Private** means the infrastructure is yours alone; **sovereign** means you keep authority over the data, the
>   operations, the applicable law and your suppliers.
> - Surveys of 2026 show inference (using a model to answer requests) moving to **private clouds**, for **data
>   protection**, **sovereignty** and **cost control**.
> - OpenStack brings what that needs: **data on site**, **projects isolated** from each other, GPUs given by Nova, and
>   an open source stack you control. The models must be **open-weight**.
> - The EU AI Act applies to the **providers and users of AI systems**; the infrastructure's part is to keep the
>   **records**: who used which model version, when, with which data.

**Before you start.** [For decision makers](index.md).

## Private and sovereign: two different words

The two words are often used together, and they do not mean the same thing. This section is background: there is no
single legal definition of "sovereign", so ask anyone who uses the word which of the four questions below they mean.

- **Private** says who shares the infrastructure: nobody. The servers are dedicated to your organisation, in your own
  data centre or at a host.
- **Sovereign** says who has authority over it. It is answered by four questions, not by yes or no.

| Question | What to check | What OpenStack changes |
|---|---|---|
| **Where is the data?** | Models, prompts, documents, logs and backups: in which country, on whose servers | They stay on servers you choose |
| **Who operates it?** | Who holds administrator access, and from where; who is called at night | Your team, or a provider you choose |
| **Which law applies?** | The law that binds the operator and its suppliers: could another country's law give access to your data | The software has no owner that could be compelled; the operator's legal seat still matters |
| **What do you depend on?** | Hardware, software, models and licences: can you keep running, or replace one, if a supplier stops | Open source stack and open-weight models are replaceable; GPUs still come from a few vendors |

A private cloud is not sovereign by itself: dedicated servers operated by a company under another country's law, or
software that stops without a licence server abroad, answer the first question and not the others. Sovereignty comes
in degrees, question by question.

## Why companies bring AI home

Two surveys of 2026 give the trend.

| Survey | Who answered | What it finds |
|---|---|---|
| VMware Private Cloud Outlook 2026 | 1,800 IT decision-makers | 56 % run or plan to run AI inference on private cloud |
| | | Public cloud use for these workloads fell from 56 % to 41 % in a year |
| | | Main new requirements of AI: data protection and privacy (37 %), security and control (36 %) |
| Digital Realty | 2,131 IT decision-makers | Half host their AI models in private clouds |
| | | 32 % treat sovereign AI as a requirement, 54 % are exploring it |
| | | 40 % cite a lack of specialised infrastructure as a main barrier |

Sources: [DOC: [VMware Private Cloud Outlook 2026](https://www.vmware.com/docs/private-cloud-outlook-2026)],
[DOC: [Virtualization Review on the Digital Realty survey](https://virtualizationreview.com/articles/2026/09/29/ai-infrastructure-tops-enterprise-ai-challenges-survey-finds.aspx)].
These are answers to surveys, as their authors publish them, not measurements of the market.

The OpenInfra community, which develops OpenStack, has a Digital Sovereignty working group that started discussions
on sovereign AI in 2026 [DOC: [OpenInfra newsletter, September 2026](https://openinfra.org/blog/openinfra-newsletter-september-2026/)].

## What OpenStack brings

| Need | What OpenStack gives | Where the site explains it |
|---|---|---|
| Data stays on site | Models, prompts, documents and logs on your servers, in your country | [Store models and data](../run/store-models-and-data.md) |
| Isolation between teams | Projects, quotas, networks and security groups per team; GPU hosts kept for GPU work | [Scheduling and capacity](../gpus/scheduling.md) |
| GPUs as a service | Flavors with a whole GPU or a vGPU, given by Nova | [GPUs in OpenStack](../gpus/index.md) |
| No lock-in | An open source stack, and open-weight models you can replace | [Open weights and licences](../understand/open-weights-and-licences.md) |
| Kubernetes when needed | Clusters on GPU instances | [Kubernetes for AI](../run/kubernetes-for-ai.md) |

## What it does not bring

- **The largest closed models.** Models that are only offered as a hosted service cannot run on your cloud. Check that
  an open-weight model is good enough for your tasks, in a pilot.
- **Skills.** GPUs, drivers, inference servers and models are a new layer to run, with its own on-call.
- **Supply, power and cooling.** Recent GPUs draw up to 1,400 W each ([Four GPUs, three generations](../hardware/gpu-generations.md)).
- **Users.** A private platform is cheap per token only when it is busy ([The cost of a token](../run/cost-of-a-token.md)).

## A reference architecture

```mermaid
flowchart TB
    U["Your users and applications<br/>signed in with the company's accounts"] --> GW["Front door<br/>who may ask, how much, and a record of it"]
    GW --> INF["The models<br/>answer on your GPUs"]
    GW --> RAG["Your documents<br/>searched to ground the answers"]
    AG["AI agents"] --> T["Tools, read-only"]
    T --> OS
    INF --> OS["Your OpenStack cloud<br/>GPUs, network, storage, separation between teams"]
    RAG --> OS
%% narrow:
%% flowchart TB
%%     U["Your users and applications<br/>signed in with the<br/>company's accounts"] --> GW["Front door<br/>who may ask, how much,<br/>and a record of it"]
%%     GW --> INF["The models<br/>answer on<br/>your GPUs"]
%%     GW --> RAG["Your documents<br/>searched to<br/>ground the<br/>answers"]
%%     AG["AI agents"] --> T["Tools,<br/>read-only"]
%%     T --> OS
%%     INF --> OS["Your OpenStack cloud<br/>GPUs, network, storage,<br/>separation between teams"]
%%     RAG --> OS
```

Read it from the top: users never reach a model directly; the front door knows who asks; the models run on GPUs your
cloud hands out; agents get tools that can only read.

| In the picture | What it is called | Where the site explains it |
|---|---|---|
| Front door | An AI gateway: keys per team, quotas, budgets, logs | [An AI gateway for many teams](../run/ai-gateway.md) |
| The models | Inference servers (vLLM, llm-d) on GPU instances or Kubernetes workers | [Serve a model](../run/serve-a-model.md), [Distributed inference](../run/distributed-inference.md) |
| Your documents | RAG: an embedding model and a vector index | [Ask your own runbooks](../operators/ask-your-runbooks.md) |
| Tools, read-only | MCP servers with a read-only role | [Tools for agents: MCP](../operators/tools-for-agents-mcp.md) |
| Your OpenStack cloud | Nova (GPUs), Neutron, Cinder, Swift or Ceph (models, data), Keystone (projects) | [GPUs in OpenStack](../gpus/index.md) |

## Regulation: what the infrastructure must keep

This section is a summary for infrastructure teams, not legal advice.

- **General-purpose AI models.** The AI Act's obligations for providers of general-purpose AI models apply since
  2 August 2025; the European Commission can enforce them, with fines, from 2 August 2026
  [DOC: [AI Act Service Desk](https://ai-act-service-desk.ec.europa.eu/en/ai-act/faq/commissions-enforcement-powers-related-ai-act-obligations-providers-most-advanced-models)].
  A company that only runs a published model is usually not its provider; your legal team decides.
- **High-risk systems.** The "digital omnibus", Regulation (EU) 2026/1744 in force since 27 July 2026, moved the
  application of the rules for high-risk systems of Annex III to 2 December 2027, and of Annex I to 2 August 2028
  [DOC: [AI Act Explorer, Digital Omnibus on AI](https://artificialintelligenceact.eu/ai-act-explorer/digital-omnibus/)].

Whatever the classification of a use, the infrastructure is where the evidence lives. Keep, for each request or at
least each application: the model and its version, the team or application, the time, and where the data went. The
gateway and the model catalogue are the natural places
([Store models and data](../run/store-models-and-data.md)).

## Common mistakes

- **"Private means safe."** A private platform with admin agents and shared keys is less safe than a well-run public
  service. Isolation, least privilege and records still have to be built.
- **Buying GPUs before a pilot.** The model may not be good enough, or the users not numerous enough.
- **Treating the AI Act as the infrastructure team's job alone.** The team keeps the records; the classification of
  uses is a legal and business decision.

## Check yourself

??? question "A company rents dedicated servers from a provider under another country's law. Private, sovereign, or both?"

    Private, because the servers are not shared. Not fully sovereign: the data is in a known place, but the law that
    binds the operator may give another country access.

??? question "Name two things OpenStack brings to a private AI platform."

    Data on site, and isolation between teams (projects, quotas, networks); also GPUs as a service through Nova, and an
    open source stack.

??? question "What should the infrastructure record for each AI application?"

    The model and its version, who used it (team or application), when, and where the data went.

## Go further

- [VMware Private Cloud Outlook 2026](https://www.vmware.com/docs/private-cloud-outlook-2026),
  [AI Act Explorer, Digital Omnibus](https://artificialintelligenceact.eu/ai-act-explorer/digital-omnibus/),
  [OpenStack for AI white paper](https://www.openstack.org/openstack-for-ai-white-paper).
- Next page: [The business case on one page](business-case.md).
