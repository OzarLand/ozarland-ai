---
title: "5. AI for operators"
description: "Step 5 of OzarLand AI: what AI assistants can and cannot do on a production cloud, the OzarLand operator skills, safety rules for assistants and agents, and asking your own runbooks with RAG."
tags: [agents, skills, rag, operations, safety, learning-path]
---

# 5. AI for operators

<figure class="oz-scene"><img src="../assets/images/scenes/lighthouse-banner.webp" width="1400" height="350" alt="A lighthouse on a green cape above a calm sea, with banners on the terrace."><figcaption>The lighthouse, which guides the operators without steering their ships.</figcaption></figure>

AI is also a tool for the people who run the cloud. This step shows where it helps, where it is dangerous, and how to
keep a human in charge of every change.

> [!NOTE]
> **In one minute**
>
> - Assistants are good at **reading and explaining**; they are dangerous when they **act** on production.
> - Skills give an assistant a **method**; credentials and tools decide what it **can do**. With **MCP**, each tool is
>   a permission: start read-only, because text in logs and names can steer a model.
> - RAG lets a model answer from **your runbooks**, with citations; it finds text, it does not validate it.

| Page | What you will understand | Reading time |
|---|---|---|
| [What assistants can and cannot do](what-assistants-can-do.md) | Reading versus acting, confident mistakes, secrets, hidden instructions. | 8 min |
| [Skills and agents](skills-and-agents.md) | The nine OzarLand operator skills, their evaluation and their validation status. | 10 min |
| [Safety rules](safety-rules.md) | Seven rules for a team, and how to set up an agent. | 8 min |
| [Tools for agents: MCP](tools-for-agents-mcp.md) | MCP servers, tools as permissions, authorization, a read-only server for on-call. | 10 min |
| [Hidden instructions](hidden-instructions.md) | Prompt injection through names, logs and tickets, and the defences that hold. | 8 min |
| [Ask your own runbooks](ask-your-runbooks.md) | RAG step by step, and what keeps answers honest. | 10 min |

**Previous step:** [4. Run AI on OpenStack](../run/index.md). Back to the [start](../index.md).
