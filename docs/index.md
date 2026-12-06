---
title: "Learn AI, then run it on OpenStack"
description: "Learn AI from zero, then run it on OpenStack: models, GPUs, Nova and Kolla-Ansible, serving and operating AI workloads, and AI that helps operators."
tags: [ai, llm, gpu, openstack, learning-path]
---

# Learn AI, then run it on OpenStack

<div class="oz-hero" markdown>
<div class="oz-plate" markdown>

<p class="oz-tagline">The island's library has a new wing: AI, from the machine up.</p>

OzarLand AI is a learning path for people who run infrastructure. It starts from zero (what a model is, why it
needs a GPU) and ends where an OpenStack operator works every day: giving GPUs to instances, serving models on a
private cloud, and using AI assistants safely on production.

It is a space of [OzarLand](https://ozarland.com/), next to [OzarLand Academy](https://academy.ozarland.com/), which
teaches how to deploy and operate OpenStack itself.

</div>
<figure class="oz-scene"><img src="assets/images/scenes/hero-great-book.webp" width="1280" height="800" alt="A young explorer in a blue cape and boots stands beside a great open book on a lectern, in a sunny library open on the sea."></figure>
</div>

> [!NOTE]
> **In one minute**
>
> - **Five steps,** each building on the previous one: about six and a half hours of reading in all, or a
>   [short path](start/how-to-learn.md#three-reading-paths) of eight pages in an hour and a half.
> - **One page, one idea.** Every page opens with what you will understand, and closes with three questions to check
>   yourself ([How to learn with this site](start/how-to-learn.md)).
> - **Every claim is sourced.** A statement you could act on says where it comes from
>   ([Conventions](start/conventions.md)).
> - **Deciding rather than configuring?** Start with [For decision makers](decide/index.md): five questions, and
>   [private and sovereign AI on OpenStack](decide/private-and-sovereign-ai.md).
> - **Nothing was run on GPU hardware by the maintainers.** Pages say where a test is needed, and feedback from the
>   community is welcome.

## The learning path

<figure class="oz-scene"><img src="assets/images/scenes/chapters-map.webp" width="1200" height="675" loading="lazy" alt="An open parchment book shows an island with a continuous dotted route connecting circular markers."><figcaption>Five steps across the island, from the first idea of a model to AI that helps the operators.</figcaption></figure>

<div class="grid cards" markdown>

- **[1. Understand AI](understand/index.md)**

    ---

    What a model is, how a large language model answers, mixture-of-experts and thinking models, and the four ways AI
    is used: training, fine-tuning, retrieval (RAG) and agents. Each one asks something different of the
    infrastructure.

- **[2. The hardware](hardware/index.md)**

    ---

    Why AI runs on GPUs, how much GPU memory a model needs, how GPUs are linked together, and the ways one GPU is
    shared: passthrough, vGPU, MIG, time-slicing.

- **[3. GPUs in OpenStack](gpus/index.md)**

    ---

    How a GPU reaches an instance through Nova: PCI passthrough, virtual GPUs, scheduling with Placement, Kolla-Ansible,
    live migration and maintenance, Cyborg.

- **[4. Run AI on OpenStack](run/index.md)**

    ---

    Serve a model in a GPU instance, size a platform for its users, run Kubernetes on GPU instances, distributed
    inference with llm-d, store models, train across servers, and operate it all.

- **[5. AI for operators](operators/index.md)**

    ---

    What AI assistants can and cannot do on a production cloud, the OzarLand operator skills, tools for agents with
    MCP, hidden instructions, safety rules, and how to ask questions of your own runbooks.

</div>

## Who it is for

<figure class="oz-scene"><img src="assets/images/scenes/community-scriptorium.webp" width="1200" height="800" loading="lazy" alt="Six OzarLand characters, including Noor in a wheelchair with an abacus, work around a map-covered table in a bright library."></figure>

- **Infrastructure and OpenStack engineers** who are asked to "host AI" and want to understand what they host.
- **Newcomers to AI** who prefer to learn it from the machine up rather than from the application down.
- **Architects** who must choose between sharing GPUs and dedicating them, between virtual machines and bare metal.
- **Decision makers** who must say whether to run AI on their own cloud, for what and at what cost
  ([For decision makers](decide/index.md)).

No mathematics is needed beyond multiplication: the numbers that matter for infrastructure (memory, bandwidth, how many
users per GPU) are worked out on the page.

## Where to start

<figure class="oz-scene"><img src="assets/images/scenes/author-desk.webp" width="1200" height="800" loading="lazy" alt="An open blank book, quill, inkwell, brass lantern and rolled maps sit on a writing desk beside a sea-facing window."></figure>

1. [How to learn with this site](start/how-to-learn.md): how the pages are built and three reading paths.
2. [Conventions](start/conventions.md): the evidence labels and the versions the pages read.
3. [Glossary](reference/glossary.md): the words used everywhere, each in two sentences.
