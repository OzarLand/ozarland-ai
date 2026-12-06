---
title: "Tools for agents: MCP"
description: "The Model Context Protocol (MCP): how an agent gets tools, what an MCP server for OpenStack should and should not expose, authorization through your identity provider, and the security rules of the specification."
tags: [agents, mcp, tools, security, operations]
---

# Tools for agents: MCP

> [!NOTE]
> **In one minute**
>
> - The **Model Context Protocol** (MCP) is the common way to give an AI application tools and data: the application
>   connects to **MCP servers**, each offering tools such as "list servers" or "read a log".
> - An MCP server is a **permission**: whatever its tools can do, the agent can do. For OpenStack, start with
>   **read-only tools** under a read-only role.
> - The specification asks for **user consent before any tool call**, tokens issued **for that server only**, and the
>   **smallest scopes**: the same rules as for any automation.

**Before you start.** [What assistants can and cannot do](what-assistants-can-do.md) and
[Safety rules](safety-rules.md).

## What MCP is

MCP is an open protocol between AI applications and the systems they use. It names three roles: **hosts**, the AI
applications; **clients**, the connectors inside a host; and **servers**, the services that offer context and
capabilities. A server offers **tools** (functions the model can call), **resources** (data to read) and **prompts**
(templates for users) [DOC: [MCP specification 2026-07-28](https://modelcontextprotocol.io/specification/2026-07-28)].
It is an open standard, governed by a foundation under the Linux Foundation since December 2025, not the product of
one vendor
[DOC: [Agentic AI Foundation, MCP update of July 2026](https://aaif.io/blog/mcp-graduates-to-enterprise-infrastructure-stateless-architecture-formal-governance-and-security)].
For an operator, one word of this matters most: **tools**. Each tool is something the model can do on your systems.

```mermaid
flowchart TB
    P["Operator"] --> H["AI application (host)<br/>with its model"]
    H --> C1["MCP client"]
    H --> C2["MCP client"]
    C1 --> S1["MCP server: OpenStack<br/>read-only tools"]
    C2 --> S2["MCP server: runbooks<br/>resources"]
    S1 -->|"reader role"| OS["OpenStack APIs"]
```

## A tool is a permission

The specification says it in its own words: tools "represent arbitrary code execution and must be treated with
appropriate caution", hosts "must obtain explicit user consent before invoking any tool", and descriptions of tools
are untrusted unless they come from a trusted server
[DOC: [MCP specification 2026-07-28, security and trust](https://modelcontextprotocol.io/specification/2026-07-28)].

For an OpenStack team, this gives a simple design for an MCP server:

| Expose | Do not expose, or only behind a human approval |
|---|---|
| List servers, ports, hypervisors, services, agents; show one resource | Create, delete, rebuild, evacuate, migrate |
| Read recent logs of a service, with secrets filtered | Restart a service, purge a queue, reset a cluster node |
| Read the runbooks and their validation status | Edit configuration, run `kolla-ansible` |

The server runs with an OpenStack role that can only read ([Safety rules](safety-rules.md#setting-up-an-agent)), so
that a mistake or a manipulation of the model cannot turn into a change, whatever the model is told.

## Authorization: tokens for this server, scopes as small as possible

When an MCP server is reached over the network, the specification says how users and applications prove who they
are, with access tokens as on any web API. Its security best practices state
that MCP servers "MUST NOT accept any tokens that were not explicitly issued for the MCP server": passing a user's
token through to another API is forbidden. They recommend a minimal initial set of scopes, raised step by step when a
privileged operation is first attempted, and warn against wildcard scopes such as `admin:*`
[DOC: [MCP security best practices](https://modelcontextprotocol.io/specification/2026-07-28/basic/security_best_practices)].

The July 2026 update added an enterprise-managed authorization, so that access to MCP servers can be managed centrally
through the company's identity provider
[DOC: [Agentic AI Foundation, MCP update of July 2026](https://aaif.io/blog/mcp-graduates-to-enterprise-infrastructure-stateless-architecture-formal-governance-and-security)].
For an OpenStack team, the useful question is the same as for Keystone: who may use which tool, on which project, and
where is it logged.

## Local servers run with your rights

Many MCP servers are programs started on the operator's own machine. The specification warns that a local server
runs with the privileges of the client, and asks clients to show the exact command before starting a new one and to
run servers in a sandbox [DOC: [MCP security best practices](https://modelcontextprotocol.io/specification/2026-07-28/basic/security_best_practices)].
An operator's laptop holds `clouds.yaml` and SSH keys: install a local MCP server only from a source you trust, as you
would a script that runs as you.

## Worked example: an MCP server for the on-call team

> [!TIP]
> **On the island.** Ren's team wants [the island's assistant](../start/the-island-case.md) to look at the cloud
> itself, not only at the runbooks. Davi asks for read-only tools first.

A team wants its assistant to answer "why are these VMs in ERROR?" with facts, not guesses.

1. **Tools:** `server_show`, `server_list --status ERROR`, `compute_service_list`, `instance_action_list`,
   `nova_compute_log_tail` (filtered for secrets). Nothing that changes state.
2. **Identity:** the MCP server uses an OpenStack application credential with a reader role on the projects of the
   team; operators sign in to the MCP server through the company's identity provider.
3. **Records:** every tool call is logged with the operator who asked, as for any command.
4. **Changes:** the assistant proposes the fix and its safety case; a person runs it
   ([Safety rules](safety-rules.md)).

> [!IMPORTANT]
> **Not tested here** [NOT AVAILABLE: no maintainer lab]. Building or running such a server has not been done by the
> maintainers.
> Reports from the community are welcome: [Contribute](https://github.com/OzarLand/ozarland-ai/blob/main/CONTRIBUTING.md).

## Common mistakes

- **One MCP server with admin credentials "to keep it simple".** The model can then do anything admin can, including
  what a hidden instruction asks ([Hidden instructions](hidden-instructions.md)).
- **Trusting a tool because of its description.** Descriptions are text from the server; the specification treats them
  as untrusted unless the server is trusted.
- **Forwarding the operator's own token to OpenStack.** Token passthrough is forbidden by the specification: the MCP
  server has its own credentials, scoped to what its tools need.

## Check yourself

??? question "The on-call team asks to add a `server_reboot` tool to its read-only MCP server, 'for convenience'. What changes?"

    Everything: a tool is a permission. The agent could then reboot any server its credential reaches, including
    when a text it reads steers it. The server would need a role that can write, and each call a person's consent.
    Keep the read-only server as it is; a reboot stays an action a person decides and runs.

??? question "Why give an OpenStack MCP server a reader role, even if the assistant is told never to change anything?"

    Because safety comes from what the credentials allow. A model can be wrong or manipulated; a reader role cannot
    change anything whatever it is told.

??? question "What does the specification say about tokens an MCP server receives?"

    It must not accept tokens that were not issued for it, and must not pass them through to other APIs.

## Go further

- [MCP specification 2026-07-28](https://modelcontextprotocol.io/specification/2026-07-28),
  [MCP security best practices](https://modelcontextprotocol.io/specification/2026-07-28/basic/security_best_practices).
- Next page: [Hidden instructions](hidden-instructions.md).
