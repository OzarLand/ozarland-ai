---
title: "Glossary"
description: "The words of OzarLand AI, each explained in two sentences: models, tokens, GPUs, GPU memory, sharing a GPU, and OpenStack terms."
tags: [glossary]
---

# Glossary

Each word in two sentences: what it is, then why it matters to someone who runs infrastructure. The definitions are
background ([Conventions](../start/conventions.md#background)); the pages of each step go further. The glossary grows
with the steps.

## Models

Model
:   A program whose behaviour is learned from data instead of written by hand. For infrastructure, a model is mostly a
    large file of numbers that must be loaded into memory before it can answer
    ([What a model is](../understand/what-is-a-model.md)).

Parameter (weight)
:   One of the numbers a model learned; a model has billions of them. The number of parameters, multiplied by the size
    of each one, gives the memory the model needs.

Training
:   Computing the parameters of a model from data, over days or weeks on many GPUs. It needs the most compute and the
    fastest links between GPUs.

Inference
:   Using a trained model to answer a request. It is what most private clouds will host, and it is limited mostly by
    GPU memory and memory bandwidth.

Fine-tuning
:   Training an existing model a little more, on your own data, to adapt it. It needs far less compute than training
    from scratch, but more than inference.

Large language model (LLM)
:   A model trained on text that predicts the next piece of text. Chat assistants are built on LLMs.

Token
:   The piece of text a language model reads and writes, often part of a word. Speed and cost are counted in tokens per
    second ([How a large language model answers](../understand/how-an-llm-answers.md)).

Prefill and decode
:   The two phases of answering: reading the whole prompt at once (prefill), then writing the answer one token at a time
    (decode). Prefill is limited by compute, decode by memory bandwidth.

Context window
:   The number of tokens a model can take into account at once: the question, the documents given to it and its own
    answer. A longer context needs more GPU memory while the model runs.

KV cache
:   What a language model keeps in GPU memory for every token already processed, so that it does not recompute it. It
    grows with the context and the number of users, and can outgrow the weights
    ([How much memory a model needs](../hardware/memory-a-model-needs.md#the-kv-cache)).

Dense model and mixture-of-experts (MoE) model
:   In a dense model every weight takes part in every token; in a mixture-of-experts model a router picks a few blocks
    of weights, the experts, for each token. An MoE model needs the memory of all its parameters but decodes at the
    speed of its active ones ([How a large language model answers](../understand/how-an-llm-answers.md#dense-models-and-mixture-of-experts-models)).

Reasoning (thinking) model
:   A model that writes intermediate steps before its answer. Those steps are tokens like any other: they cost decode
    time and KV cache memory, even when the application hides them.

Open-weight model
:   A model whose weights can be downloaded and run on your own GPUs. Its licence says what you may do with it; open
    weights alone do not make it open source ([Open weights and licences](../understand/open-weights-and-licences.md)).

Quantization
:   Storing each parameter with fewer bits (for example 8 or 4 instead of 16). The model then needs less GPU memory,
    usually with a small loss of quality.

LoRA
:   A way to fine-tune a model by training a small set of extra parameters instead of all of them. It needs far less
    GPU memory than a full fine-tuning.

Embedding
:   A list of numbers that represents the meaning of a text; texts with close meanings get close embeddings. RAG uses
    embeddings to find the passages that match a question.

RAG (retrieval-augmented generation)
:   Giving a model the passages of your own documents that match a question, before it answers. It lets a model answer
    from your runbooks without being trained on them ([Four uses](../understand/four-uses.md)).

Agent
:   A model that can call tools (run a command, read a file, query an API) to reach a goal over several steps. On a
    production cloud, what it is allowed to call is the main question.

MCP (Model Context Protocol)
:   The open protocol through which an AI application connects to servers that offer tools, data and prompts. Each tool
    of an MCP server is a permission given to the model ([Tools for agents: MCP](../operators/tools-for-agents-mcp.md)).

Prompt injection
:   Instructions written in the data a model reads (a log, a ticket, an instance name) that steer it. No filter stops it
    for sure; least privilege limits the damage ([Hidden instructions](../operators/hidden-instructions.md)).

Skill
:   A folder of instructions and reference files that an assistant loads when a task matches it. It gives a method,
    not new access ([Skills and agents](../operators/skills-and-agents.md)).

Distributed inference
:   Serving one model with many coordinated servers: routing by KV cache, prefill and decode on different instances,
    experts spread over GPUs. llm-d does it on Kubernetes ([Distributed inference](../run/distributed-inference.md)).

AI gateway
:   A service in front of the models of a platform that gives each team a key, quotas in tokens, budgets and logs, and
    routes model names to servers ([An AI gateway for many teams](../run/ai-gateway.md)).

Inference server
:   The program that loads a model on the GPU and answers requests over HTTP, batching many users together. vLLM is
    one ([Serve a model](../run/serve-a-model.md)).

## Hardware

GPU
:   A processor made of thousands of small cores that run the same operation on many numbers at once. The calculations
    of a model are of that kind, so they run much faster on a GPU than on a CPU ([Why GPUs](../hardware/why-gpus.md)).

HBM (high-bandwidth memory)
:   The memory stacked next to a data-centre GPU, read at several terabytes per second. Its bandwidth sets the speed of
    decoding.

GPU memory (VRAM)
:   The memory on the GPU board itself, separate from the server's RAM. A model must fit in it, which makes it the first
    limit to check.

NVLink
:   NVIDIA's direct link between GPUs, much faster than PCIe. It matters when one model is split over several GPUs
    ([Linking GPUs](../hardware/linking-gpus.md)).

Tensor parallelism
:   Splitting every layer of a model over several GPUs, which then exchange data at every layer. It needs the fastest
    links between those GPUs.

RDMA
:   Remote direct memory access: a network card reads or writes another machine's memory without its CPU. Training
    across servers relies on it, over InfiniBand or RoCE.

Passthrough
:   Giving a whole physical device, such as a GPU, to one virtual machine. The guest drives it directly, with almost no
    loss of performance, and no other guest can use it.

vGPU
:   A slice of a physical GPU presented to a virtual machine as a GPU of its own, by the vendor's driver on the host.
    Several guests share one physical GPU, in turns (time-sliced) or on MIG instances (MIG-backed)
    ([Sharing a GPU](../hardware/sharing-a-gpu.md)).

MIG (Multi-Instance GPU)
:   A feature of some NVIDIA data-centre GPUs that cuts one GPU into isolated instances, each with its own memory and
    cores. Unlike time-sharing, one instance cannot slow down another.

XID error
:   An error the NVIDIA driver reports for a driver or hardware fault on a GPU. It is the first GPU signal to alert on
    ([Operate it](../run/operate-it.md)).

NCCL
:   NVIDIA's library for exchanges between GPUs, used by training frameworks. Its settings choose which network the
    exchanges use ([Train across servers](../run/train-across-servers.md)).

IOMMU
:   The part of a server that controls which memory a device may read and write. It must be on for a device to be given
    safely to a virtual machine ([PCI passthrough in Nova](../gpus/pci-passthrough.md)).

VFIO (`vfio-pci`)
:   The Linux framework, and its driver, that hands a device to QEMU. A GPU given whole to a guest is bound to
    `vfio-pci` instead of the vendor driver.

SR-IOV and virtual function (VF)
:   SR-IOV lets one PCI device appear as several, called virtual functions. Recent NVIDIA GPUs deliver vGPUs as virtual
    functions ([How a GPU reaches a guest](../gpus/four-ways.md)).

Mediated device (mdev)
:   A virtual device created by a host driver from a physical one, such as a vGPU cut from a GPU. Nova creates them
    from the types listed in `[devices] enabled_mdev_types` ([Virtual GPUs in Nova](../gpus/vgpu.md)).

## OpenStack

Nova
:   The OpenStack compute service: it creates instances and decides on which host each one runs. Giving a GPU to an
    instance is configured in Nova.

Placement
:   The OpenStack service that counts the resources of each host (CPU, memory, GPUs) and what is used. Nova asks it which
    hosts can take an instance.

Dynamic Resource Allocation (DRA)
:   The Kubernetes way for a pod to describe the device it needs (model, memory, MIG profile) instead of a count of
    GPUs. It chooses among the GPUs Nova already gave the workers ([GPUs in Kubernetes with DRA](../run/gpus-in-kubernetes-with-dra.md)).

Flavor
:   The size of an instance: CPUs, memory, disk, and extra requirements such as a GPU. Users get a GPU by choosing a
    flavor that asks for one.

Resource provider and resource class
:   In Placement, a resource provider is something that has resources (a host, or one GPU of a host); a resource class
    is a kind of resource (`VCPU`, `VGPU`, `CUSTOM_PCI_10DE_20B5`). A flavor asks for amounts of classes.

Trait
:   A label on a resource provider, such as `CUSTOM_GPU_A100`. Flavors can require or forbid traits, which is how you
    pick a GPU model or keep GPU hosts for GPU instances ([Scheduling and capacity](../gpus/scheduling.md)).

PCI alias
:   A name, set in Nova's configuration, for a kind of PCI device. A flavor asks for devices by alias, for example
    `pci_passthrough:alias = a100:1`.

Cyborg
:   The OpenStack accelerator service, which discovers devices and hands them to Nova through device profiles. For GPUs
    it is optional ([Cyborg or Nova alone](../gpus/cyborg.md)).
