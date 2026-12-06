---
title: "Serve a model"
description: "An inference server on an OpenStack GPU instance, end to end: flavor, image and guest driver, vLLM's OpenAI-compatible server, a first request, and how to expose it safely."
tags: [inference, vllm, serving, gpu, openstack]
---

# Serve a model

> [!NOTE]
> **In one minute**
>
> - Serving a model means running an **inference server**: a program that loads the model on the GPU and answers
>   requests over HTTP.
> - On OpenStack, that is a GPU instance (step 3), a guest driver, a container, and one command.
> - The server's job is to keep the GPU busy: it **batches** requests from many users and manages the KV cache.

**Before you start.** [How a large language model answers](../understand/how-an-llm-answers.md),
[How much memory a model needs](../hardware/memory-a-model-needs.md), [3. GPUs in OpenStack](../gpus/index.md).

## The pieces, from the hardware up

```mermaid
flowchart TB
    U["Users and applications"] -->|"HTTPS, OpenAI-compatible API"| LB["Proxy or load balancer<br/>TLS, keys"]
    LB --> S["Inference server (vLLM)<br/>in a container"]
    ST[("Volume or object storage<br/>model weights")] -->|"loaded at start"| S
    S --> D["CUDA and NVIDIA guest driver<br/>inside the instance"]
    D --> G["GPU given by Nova<br/>passthrough or vGPU"]
```

| Layer | Who provides it | Note |
|---|---|---|
| GPU instance | The cloud operator | A flavor from step 3 |
| Guest driver | The image | Whole GPU: the standard NVIDIA driver. vGPU: the vGPU guest driver and a licence |
| Container runtime and NVIDIA Container Toolkit | The image | Lets a container see the GPU |
| Inference server | The application team | vLLM here; others exist |
| Model | The application team | Downloaded once, kept on a volume or in object storage |

## Why an inference server and not a script

A script that loads a model and answers one question at a time leaves the GPU idle most of the time. An inference
server batches the requests of many users into each pass over the weights, and manages GPU memory for the KV cache of
every request in flight ([Prefill and decode](../understand/how-an-llm-answers.md)). This is background; the details are
in each server's documentation.

## vLLM in one command

vLLM is an open-source inference server with an **OpenAI-compatible API**: tools written for that API work with it.
`vllm serve <model>` downloads the model from Hugging Face by default and starts a server at `http://localhost:8000`;
`--api-key` (or `VLLM_API_KEY`) makes it require a key
[DOC: [vLLM quickstart](https://docs.vllm.ai/en/latest/getting_started/quickstart/)]. It offers, among others,
`/v1/chat/completions`, `/v1/completions` and `/v1/embeddings`
[DOC: [vLLM online serving](https://docs.vllm.ai/en/latest/serving/online_serving/)].

Three options matter first [DOC: [Red Hat AI Inference, key vLLM server arguments](https://docs.redhat.com/en/documentation/red_hat_ai_inference/3.4/html/vllm_server_arguments/key-server-arguments-server-arguments)]:

| Option | What it does | Why you care |
|---|---|---|
| `--gpu-memory-utilization` | Share of GPU memory vLLM takes, 0.9 by default | vLLM reserves it at start: `nvidia-smi` shows the GPU "full" even when idle |
| `--max-model-len` | Longest context accepted, in tokens | Lower it if the model's default context does not fit in memory |
| `--tensor-parallel-size` | Number of GPUs the model is split over | For models larger than one GPU |

## Worked example: an 8B model on one GPU instance

> [!TIP]
> **On the island.** This is the first replica of [the island's assistant](../start/the-island-case.md): the 8B
> model, with requests limited to about 8,000 tokens.

```console
# 1. In the instance: the GPU is visible
nvidia-smi

# 2. Start the server in a container, as in vLLM's Docker guide
docker run --runtime nvidia --gpus all --ipc=host -p 8000:8000 \
  -v /srv/models:/root/.cache/huggingface \
  -e VLLM_API_KEY=change-me \
  vllm/vllm-openai:v0.34.0 \
  --model Qwen/Qwen3-8B --max-model-len 8192

# 3. First request
curl http://localhost:8000/v1/chat/completions \
  -H "Authorization: Bearer change-me" -H "Content-Type: application/json" \
  -d '{"model": "Qwen/Qwen3-8B", "messages": [{"role": "user", "content": "What is Nova?"}]}'
```

Line by line: `--runtime nvidia --gpus all` gives the container the instance's GPUs (NVIDIA Container Toolkit);
`--ipc=host` gives it the shared memory it needs; the volume keeps the downloaded model across restarts; the key
protects the API [DOC: [vLLM with Docker](https://docs.vllm.ai/en/latest/deployment/docker/)].

Two choices in this example are deliberate:

- **The image is pinned** to a vLLM release (`v0.34.0`, published on 16 November 2026), never `latest`: `latest`
  changes without warning, and a restart could then bring a different server. Upgrade on purpose, as for any service.
- **The model is small and openly licensed.** Qwen3-8B has 8.2 billion parameters, about 16 GB in BF16, under the
  Apache 2.0 licence [DOC: [Qwen3-8B model card](https://huggingface.co/Qwen/Qwen3-8B)]: it fits on one data-centre
  GPU with room for the KV cache. It is a *thinking* model by default, so expect longer answers than its size suggests
  ([Models that think](../understand/models-that-think.md)).

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. Running this exact sequence has not been done by the
> maintainers.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Exposing it safely

- **Never expose port 8000 directly to the Internet.** Put a load balancer or reverse proxy in front (Octavia, or a
  proxy in the instance), with TLS.
- **Security groups**: allow the port only from the proxy or the users' networks.
- **Keys**: one per client application, rotated; vLLM accepts several keys
  [DOC: [vLLM quickstart](https://docs.vllm.ai/en/latest/getting_started/quickstart/)].
- **Licences of models**: each model has its own licence; read it before serving it to users.

## Common mistakes

- **"The GPU is full, something is wrong."** vLLM reserves memory at start by design.
- **Downloading the model at every restart.** Keep it on a volume or in object storage ([Store models and data](store-models-and-data.md)).
- **One instance per user.** One server batches many users; that is what keeps the GPU busy.

## Check yourself

??? question "Why does `nvidia-smi` show 90% of memory used on an idle vLLM server?"

    vLLM reserves a share of GPU memory at start (0.9 by default) for the weights and the KV cache.

??? question "What makes a client written for OpenAI's API work with vLLM?"

    vLLM offers an OpenAI-compatible API, with endpoints such as `/v1/chat/completions`.

??? question "Which option do you lower when a model's default context does not fit?"

    `--max-model-len`.

## Go further

- Next page: [Store models and data](store-models-and-data.md).
