# manifest-template-workbench

A reusable, tool-agnostic template that gives AI agents durable context and a methodical way of working in repositories that are **not** about code: operations, routine work, one-off projects, and repos that build up a set of procedures over time.

It is the counterpart of the sibling **coding template**, `manifest-template`, which does the same for code repositories with a spec-driven (SDD) way of working.

> **Status:** early design (November 2026). The scaffolding, vocabulary, and layout are in place. The lifecycle, the authority rule, and the flow skills are still being designed. See [Status and roadmap](#status-and-roadmap).

## Intention

Once applied to a non-coding repo, this template gives agents:

- **durable context** about the work, the systems it touches, and the decisions behind it;
- **a methodical way to plan work**, in the spirit of SDD in the coding template;
- **a way to learn procedures** from a person, practise them safely, and then run them under a status that stays supervised until the user permits an autonomous run;
- **a structured place for the documents people use**, kept where agents can use them too;
- **clear limits** on actions that cannot be undone or that reach the outside world.

It borrows as much as it can from the coding template: personas, rules, routing, the sanitise skills, scripts, and the planning lifecycle.

## The kinds of work it supports

1. **Never-ending routine.** The same flow is repeated every day.
2. **Learn, do once, finish.** The repo learns how to perform one task, performs it once, and then ends.
3. **Learn flow after flow.** The repo learns one flow, then another, then another. Any flow may be run at any time.

### Types of work, not types of repo

The template is not split into repo types. It has one structure and gives it **types of work** instead. The three kinds above are mixes of the same three building blocks (see [below](#three-building-blocks)).

- Real repos move from one kind to another. A one-off project often becomes "we will need this every month". With fixed repo types, each such move would be a migration.
- One structure keeps the template smaller and easier to maintain.

The root `AGENTS.md` carries one line saying what a given workbench is for.

## Core idea: flows are the source code

In a code repo, the code is the product and the manifest sits beside it. In a workbench, **flows are the source code and the agent is what runs them.** A flow is a step-by-step procedure written for an agent to follow, so it really is a program.

With that view, most of the coding template maps across:

| Coding template | Workbench |
| --- | --- |
| Source code | **Flows**: procedures the agent can run |
| Running the program | A **run** of a flow |
| Tests | **Checks**, plus **trial runs** where every outside action needs confirmation in chat |
| CI logs and git history | **Run records** |
| ADR | **Decision record**: a policy, a vendor choice, a threshold, and why |
| `reference/` (how the code is wired) | `reference/` (how systems, data sources, accounts, and people are set up) |
| PR review, merge gate | **Approval gates** on outside actions |
| `debug-agent` | Investigate a failed run or an exception |
| `wrap-up-plan` → reference doc | Move a flow from `draft` to `trial` to `production`; lessons from runs go back into the flow |

## Three building blocks

- **Mission** — a one-time outcome. It follows the same lifecycle as an epic in the coding template: initial idea → master plan → spec → plan → criteria → execute → wrap-up. The "implementation" is doing the work and producing outputs. When it is done, it is archived.
- **Flow** — a capability that can be repeated. Lifecycle: `draft` → `trial` → `production` → `retired`. Each flow has a **trigger**: a schedule, an event, or on demand. The three skills are [`flow-run`](.manifest/skills/flow-run/SKILL.md), `flow-capture`, and [`flow-write`](.manifest/skills/flow-write/SKILL.md).
- **Run** — one execution of a flow. It records inputs, the steps ticked off, check results, deviations, and a short retro.

How the three kinds of work map onto these:

| Kind of work | Building blocks |
| --- | --- |
| Never-ending routine | One or more flows with a schedule trigger. Mostly runs. |
| Learn, do once, finish | One mission whose product is outputs. It may leave no flow behind. |
| Learn flow after flow | Missions whose product is flows. Runs happen on demand. |

One question at planning time chooses between the two: **"Will this happen again?"** If yes, the work produces a flow. If no, it produces outputs.

## What is new compared with coding

1. **Authority and reversibility.** This matters most. Git makes coding mistakes reversible. Workbench actions send emails, pay invoices, and post to channels, and those cannot be undone. Each workbench needs an authority rule: what the agent may do without asking, what needs approval, and what it must never do. It is set per flow, and per step where needed.
2. **Flow status.** This makes "learns" concrete. Each flow has one status:
   - `draft`: authoring; `flow-run` warns, flags clear risks, and asks permission before running.
   - `trial`: supervised; every action needs confirmation in chat, and no irreversible real-world change is permitted.
   - `production`: trusted; acts autonomously only when the user explicitly permits it at invocation (otherwise supervised).
   - `retired`: archived; a later run falls back to supervised.

   Supervised vs autonomous defaults from that status, and the user can override it when invoking `flow-run`.
3. **Run discipline.** During a run, the agent does not improvise or edit the flow. It logs deviations and proposes changes afterwards. This plays the role of the coding rule "do not change production code to make tests pass".
4. **State between runs.** Optional. Use it when a run spans days, is too large for one sitting, or is paused to continue later. It lives beside the run records in `runs/<flow>/`, or as a pointer there when the real state lives outside the repo.
5. **Resumable runs.** A daily run that fails halfway must restart without sending anything twice. The coding template's `*.manager.md` checkpoint is the model to copy.
6. **Data sources.** Coding inputs live in the repo. Workbench inputs live in mailboxes, drives, SaaS tools, and connectors. Each workbench keeps an inventory: which system, how it is accessed, and whether access is read or write. Credentials are recorded by env-var name only.
7. **Sensitive data.** Run records touch personal or financial data. Each workbench needs a rule on what may be committed and what must be redacted or only pointed to. The same goes for binary outputs, since git handles spreadsheets badly.
8. **Confirmations in chat.** A person approves outside or irreversible actions in the chat. A quick check uses a short question. A proposal that needs time to review stops and waits for the next prompt.
9. **Cost.** Building a flow needs a strong model. Running a `production` flow can use a cheap one. The [`delegator`](.manifest/personas/delegator.agent.md) persona covers this.

## How it is laid out

Every agent starts at [`AGENTS.md`](AGENTS.md), reads [`routing.rule.md`](.manifest/rules/routing.rule.md), and opens only the file that matches its task.

- **Top level** (`library/`, `inputs/`, `outputs/`, `runs/`, `scratch/`) holds what people bring in, take away, review, or inspect.
- **`.manifest/`** holds what agents read and write to do the work: rules, decisions, references, flows, skills, personas, plans, findings, and scripts.
- **`.agents/skills/`** is a gitignored discovery shim of links to the skills. Flows are not linked there; they are run through the `flow-run` skill, so a draft flow is never picked up by accident.

The full layout, naming, and placement rules live in [`manifest-structure.rule.md`](.manifest/rules/manifest-structure.rule.md). The vocabulary lives in [`terms.rule.md`](.manifest/rules/terms.rule.md).

## Sharing with the coding template

The workbench learns from the coding template mostly once, at the start. Drift after that is expected. A later addition to one template that also suits the other is imported by hand.

- **Already imported, lightly edited:** the `plain-speaker`, `manifester`, and `delegator` personas; the routing, terms, and manifest-structure rules; `findings/`; the backlog; the `sync-skill-links` scripts; the sanitise skills (`sanitise-decision` replaces `sanitise-adr`); `re-pitch`; `create-github-repo`; and the `apply-workbench-template` and `sync-workbench-template` skills.

## Status and roadmap

**Done:**

- Vocabulary: [`terms.rule.md`](.manifest/rules/terms.rule.md) (mission, flow, run, gate, trigger, status).
- Layout and routing: [`manifest-structure.rule.md`](.manifest/rules/manifest-structure.rule.md) and [`routing.rule.md`](.manifest/rules/routing.rule.md).
- How decisions are recorded: [`decisions/README.md`](.manifest/decisions/README.md).
- Flow template, rules, and skills: [`flows/README.md`](.manifest/flows/README.md), [`flow-run`](.manifest/skills/flow-run/SKILL.md), and [`flow-write`](.manifest/skills/flow-write/SKILL.md).
- The imports listed above.
- Initial idea for the flow format, `flow-run`, `flow-capture`, and `flow-write`: [`flow.initial.md`](.manifest/plans/flow.initial.md).

**Next, in order:**

1. **Lifecycle reference.** The workbench version of the coding template's `planning-flow.ref.md`: the mission, flow, and run lifecycles and how they connect.
2. **Authority and data-handling rules.** The shape of `authority.rule.md` and `data-handling.rule.md` that each target repo fills in with its own limits.
3. **Skills:** `flow-capture` (create a flow from the steps in the current session, or change an existing flow from that session).
4. **Pilot with real cases** before polishing.

**Open questions:**

1. **Pilot cases.** Which two or three real cases, ideally one of each kind of work, should the design be tested against?
2. **Who triggers runs?** A person in an IDE session ("do today's run"). Unattended scheduled runs are not part of the current design; confirmations happen in chat.
3. **Flow details.** Frontmatter fields, run-record format, promotion and demotion rules: see the open questions in [`flow.initial.md`](.manifest/plans/flow.initial.md).

## Getting started

Open this template repo and your target repo in the same workspace, then use:

- [`apply-workbench-template`](.manifest/skills/apply-workbench-template/SKILL.md) — bootstrap a new, semi-empty, or existing repo into the workbench layout (moving approved existing files into `library/` or `.manifest/`).
- [`sync-workbench-template`](.manifest/skills/sync-workbench-template/SKILL.md) — pull recent workbench advances into a target repo that already has `.manifest/`, without undoing local changes.
- [`create-github-repo`](.manifest/skills/create-github-repo/SKILL.md) — create a new private GitHub repo first and then apply this template to it.

After cloning any workbench, rebuild the discovery shim as described in [`setup.ref.md`](.manifest/reference/setup.ref.md).
