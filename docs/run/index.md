---
title: "4. Run AI on OpenStack"
description: "Step 4 of OzarLand AI, being written: serve a model on a GPU instance, size an inference platform, Kubernetes on GPU instances, storage, multi-server training, operations."
tags: [inference, kubernetes, openstack, learning-path]
---

# 4. Run AI on OpenStack

> [!NOTE]
> **Being written.** This page says what the step will hold.

**In one minute.** With GPU instances in place, the next questions are practical: how to serve a model to users, how
many GPUs that takes, where to store models, and how to keep it running.

## What this step will hold

| Page | What you will understand |
|---|---|
| Serve a model | An inference server on a GPU instance, end to end. |
| Size an inference platform | From a number of users and a model to a number of GPUs. |
| Kubernetes for AI | A Kubernetes cluster on GPU instances, the GPU operator in the guest, and the link with the OKD section of the academy. |
| Store models and data | Object storage, Ceph and shared file systems for models and datasets. |
| Train across servers | Fast networks between instances (SR-IOV, RDMA) and GPU servers as bare metal with Ironic. |
| Operate it | Watching GPUs, maintenance windows and typical failures. |

**Previous step:** [3. GPUs in OpenStack](../gpus/index.md). **Next step:** [5. AI for operators](../operators/index.md).
