---
title: "Skills and agents"
description: "What an Agent Skill is, the nine OpenStack operator skills published by OzarLand Academy, how they load, how they were evaluated, and what their validation status means."
tags: [skills, agents, claude, evaluation, validation]
---

# Skills and agents

> [!NOTE]
> **In one minute**
>
> - A **skill** is a folder of instructions and reference files that an assistant loads when a task matches it. It
>   gives the assistant a **method**, not new powers.
> - OzarLand Academy publishes **nine OpenStack operator skills**: incidents, changes, maintenance, decisions, control,
>   automation, runbooks, VM troubleshooting, Kolla-Ansible.
> - Measured by a model on written scenarios, they raise the quality of answers and remove critical errors; **no
>   procedure in them is validated in production yet**.

**Before you start.** [What assistants can and cannot do](what-assistants-can-do.md).
Version read: ozarland-academy at commit `21f28db` ([Sources](../reference/sources.md)).

## What a skill is

A skill is a directory with a `SKILL.md` file (a name, a description of when to use it, and instructions) and
optional reference files. The assistant reads the descriptions of the skills it has, and loads a skill when the task
matches; this is background on the Agent Skills format
[DOC: [Agent Skills overview](https://docs.anthropic.com/en/docs/agents-and-tools/agent-skills/overview)].

The OzarLand skills use this open format, and their reference files are plain Markdown that people can read without
any model [CODE 1].

```mermaid
flowchart TB
    U["Your question"] --> A["Assistant reads the<br/>skills' descriptions"]
    A -->|"matches"| S["Loads SKILL.md"]
    S -->|"when needed"| R["Reads its reference files"]
    R --> ANS["Answer that follows the method:<br/>checks first, status of each procedure,<br/>who decides"]
    A -->|"no match"| G["Ordinary answer"]
```

??? abstract "Sources of this section"

    - **[CODE 1]** `ozarland-academy/docs/skills/index.md:13-17`, `ozarland-academy/docs/skills/index.md:349-353`

## The nine skills

| Skill | Ask it when you need to |
|---|---|
| `openstack-incident-analysis` | Work an incident: VMs stuck, RabbitMQ or Galera trouble, a host down, whether to evacuate |
| `openstack-change-review` | Decide whether a change is ready |
| `openstack-maintenance-planning` | Patch or repair hosts within real capacity, including GPU instances |
| `openstack-operational-decisions` | Choose between options: upgrade now or later, keep or remove a workaround |
| `openstack-control-assessment` | Find out how much control you have over a platform |
| `openstack-automation-review` | Review playbooks, scripts, auto-remediation |
| `openstack-runbook-authoring` | Write or review a runbook |
| `openstack-vm-troubleshooting` | Diagnose one instance, volume or port |
| `openstack-kolla-ansible-operations` | Run and check `kolla-ansible` commands, read a failed run |

[CODE 2]. In Claude Code they install as one plugin
[CODE 3]:

```text
/plugin marketplace add OzarLand/ozarland-academy
/plugin install openstack-operations@openstack-operator-skills
```

??? abstract "Sources of this section"

    - **[CODE 2]** `ozarland-academy/docs/skills/index.md:103-113`
    - **[CODE 3]** `ozarland-academy/docs/skills/index.md:62-63`

## How they were evaluated

Scenarios written from field cases were answered by a model with and without the skills, then graded by another
model against a rubric. On 24 scenarios: mean score 0.68 without, 0.97 with; answers with a critical error 3 without,
0 with; the right skill loaded 24 times out of 24
[CODE 4]. The page itself warns that grading by a model gives a
direction more than an exact effect size, and that the runs measure reasoning, not whether a procedure works on
OpenStack [CODE 5].

??? abstract "Sources of this section"

    - **[CODE 4]** `ozarland-academy/docs/skills/index.md:357-367`
    - **[CODE 5]** `ozarland-academy/docs/skills/index.md:381-383`

## What the validation status says

Each procedure in the skills carries a tag, such as `[LAB-VALIDATED: VM-NET-04]`, and the assistant must say it when
it recommends the procedure. At commit `21f28db`: **0 of 352** items production-validated, 163 lab-validated, 189 not
validated yet [CODE 6].
Lab-validated means it ran on a lab, by an automated agent, for the steps recorded; it is not a guarantee for your
platform.

??? abstract "Sources of this section"

    - **[CODE 6]** `ozarland-academy/docs/skills/index.md:184-192`, `ozarland-academy/docs/skills/index.md:221`

## Agents

An **agent** is an assistant that can use tools in a loop: read a file, run a command, read the result, decide the
next step. The skills keep their rules when tools are available: never run a state-changing command, run read-only
commands only when the user asks, and say which ones ran
[CODE 7]. The [Safety rules](safety-rules.md) page
turns this into a setup for your team.

??? abstract "Sources of this section"

    - **[CODE 7]** `ozarland-academy/docs/skills/shared/evidence-and-safety.md:96-101`

## Worked example: the same question, two answers

"The runbook says reset rabbit-03. Should I?"

- **Without the skill**, a typical answer gives sensible checks but assumes the node crashed.
- **With `openstack-incident-analysis`**, the answer starts from what the alert does not say: whether rabbit-03 left
  the cluster or the cluster is partitioned, because the runbook is only safe for the first case
  [CODE 8].

??? abstract "Sources of this section"

    - **[CODE 8]** `ozarland-academy/docs/skills/index.md:174-177`

## Common mistakes

- **Reading the evaluation as proof that procedures work.** It measures reasoning; procedures carry their own status.
- **Installing skills and giving the agent production credentials.** Skills shape answers; they are not a safety
  boundary on their own.
- **Ignoring the validation tag in an answer.** It tells you how much testing stands behind a step.

## Check yourself

??? question "A colleague says: 'We installed the incident skill, so the agent can now fix incidents alone.' What is wrong with that sentence?"

    A skill adds a method (what to check, in which order, when to stop), not new powers. What the agent can do is
    set by its credentials and its tools. And no procedure in the skills is validated in production yet: a person
    still decides and runs every change.

??? question "What do the evaluation scores measure?"

    The quality of the reasoning in answers, graded by a model; not whether a procedure works on OpenStack.

??? question "What does `LAB-VALIDATED` mean?"

    The procedure ran on a lab, by an automated agent, for the steps and configuration recorded; nothing more.

## Go further

- [Operator skills](https://academy.ozarland.com/skills/) on OzarLand Academy.
- Next page: [Safety rules](safety-rules.md).
