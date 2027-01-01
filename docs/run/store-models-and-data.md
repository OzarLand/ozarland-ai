---
title: "Store models and data"
description: "Where models and datasets live on OpenStack: local or block storage for a single server, object storage for model files, shared file systems for datasets, and what each costs in start time."
tags: [storage, ceph, manila, object-storage, cinder, models, datasets]
---

# Store models and data

> [!NOTE]
> **In one minute**
>
> - A model is a set of large files (gigabytes to hundreds of gigabytes) read **at start**; a dataset is read
>   **during training**, again and again.
> - Keep one reference copy of each model in **object storage**, and a local copy on each server that serves it.
> - Datasets shared by many training instances fit a **shared file system** (Manila with CephFS, for example).

**Before you start.** [Serve a model](serve-a-model.md). Version read for Kolla-Ansible: `22.2.0`
([Sources](../reference/sources.md)).

## Three kinds of storage, three uses

| Storage | OpenStack service | Good for | Watch out |
|---|---|---|---|
| Block (a volume) | Cinder | The model cache of one server | One instance at a time; start time = read speed of the volume |
| Object (S3 or Swift API) | Ceph RADOS Gateway, or Swift | The reference copy of each model, shared by all | Download at start; fast and parallel, not a file system |
| Shared file system | Manila (CephFS, NFS) | Datasets read by many training instances | Throughput of the shared system under many readers |

In Kolla-Ansible, these services are opt-in: `enable_ceph_rgw`, `enable_manila`, `enable_manila_backend_cephfs_native`
are all `false` by default.

## Why start time matters

A replica cannot answer before its weights are in GPU memory. Starting a 70B model in BF16 means reading 140 GB:

| Source | At 1 GB/s | At 5 GB/s |
|---|---|---|
| 140 GB of weights | about 2 min 20 s | about 28 s |

These are background numbers: your storage gives its own. Restarts happen at every maintenance and every new
version, so fast starts make the whole platform easier to operate.

## A simple pattern for serving

```mermaid
flowchart TB
    SRC["Model published<br/>by its authors"] -->|"checked once:<br/>licence, checksum"| OBJ[("Object storage<br/>reference copy")]
    OBJ -->|"first start only"| VOL[("Volume /srv/models<br/>cache of one server")]
    VOL -->|"every start"| SRV["Inference server"]
    SRV --> GPU["GPU memory"]
```

- **One reference copy**, uploaded once, with its checksum and licence noted.
- **No direct downloads from the Internet in production**: the instances read from your object storage.
- **A cache volume per server**, so restarts do not download again.

## Datasets for training

Training reads the dataset many times, from all training instances at once. A shared file system avoids a copy per
instance; size it for **many readers**, and check its throughput before a long run. For very large datasets, teams
often stage data in object storage and use loaders that read it in parallel; this is background, and depends on the
training framework.

## Worked example: a model catalogue

> [!TIP]
> **The city case.** Safa looks after storage. This is the catalogue Safa sets up, so that every replica
> of [the assistant](../start/the-city-case.md) loads the same checked files.

A platform team serves four models to several teams.

1. Object storage bucket `models`, one prefix per model and version, each with a `SHA256SUMS` file and the licence.
2. Each GPU instance has a 500 GB volume mounted on `/srv/models`.
3. At start, a small script copies the model from the bucket to the volume if it is missing, then checks the sums.
4. The inference server reads from `/srv/models` ([Serve a model](serve-a-model.md)).

> [!IMPORTANT]
> **Not tested by us.** Measuring the start time on your storage has not been done
> by the maintainers.
> Tried it? [Tell us](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Common mistakes

- **Every replica downloads from the Internet.** Slow, fragile, and you cannot be sure every replica got the same files.
- **A shared file system for model weights at scale.** Every restart of every replica reads the same files at once.
- **No checksum.** A truncated model file gives errors that look like bugs in the server.

## Check yourself

??? question "Where do you keep the reference copy of a model?"

    In object storage, with its checksum and licence.

??? question "The weights of a model take 60 GB. The volume reads at 0.5 GB/s; a faster one reads at 3 GB/s. How long does a replica take to load in each case, and when does it matter?"

    60 ÷ 0.5 = 120 seconds, against 60 ÷ 3 = 20 seconds, for the reading alone. It matters each time a replica
    starts: after a failure, after maintenance, or when replicas are added under load.

??? question "Which storage suits a dataset read by many training instances?"

    A shared file system, such as Manila with CephFS, sized for many readers.

## Go further

- Next page: [Size an inference platform](size-a-platform.md).

??? abstract "Sources of this page"

    The files and lines read, section by section. The trees are in [Sources](../reference/sources.md).

    - **Three kinds of storage, three uses:** `kolla-ansible/ansible/group_vars/all/ceph-rgw.yml:2`, `kolla-ansible/ansible/group_vars/all/manila.yml:2`, `kolla-ansible/ansible/group_vars/all/manila.yml:5`
