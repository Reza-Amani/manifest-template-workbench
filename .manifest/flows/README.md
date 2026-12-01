# Flows

**Repeatable procedures the agent can run.** In a workbench, flows are the source code and the agent is what runs them.

## Intention

A workbench does more than store notes—it builds repeatable operational capabilities. Instead of re-explaining the same task in every chat, you can explore a task once with an agent (or describe it in plain language) and turn the winning procedure into a durable flow. Once captured, any fresh session can run that flow reliably, safely, and with a lighter model. A later session can update that flow from the steps just followed ([`flow-capture`](../skills/flow-capture/SKILL.md)) or from a prompt ([`flow-write`](../skills/flow-write/SKILL.md)).

Examples: "process this morning's supplier invoices", "send the weekly status report", "reconcile the bank statement each month".

## How flows are created and run

Flows are operated through the `flow-*` meta-skills in [`.manifest/skills/`](../skills/):

- **[`flow-run`](../skills/flow-run/SKILL.md)** — executes a flow with status checks, in-chat human confirmations, verification checks, live resumable run records, and optional carry-over state.
- **[`flow-capture`](../skills/flow-capture/SKILL.md)** — creates a flow from the steps the user and agent followed in the current session, or changes an existing flow by learning from that session (winning steps, parameterized inputs, helpers graduated from `scratch/`, system facts placed in `reference/`).
- **[`flow-write`](../skills/flow-write/SKILL.md)** — creates a flow from a verbal description, or changes an existing flow from a prompt.

Flows are **not** linked into `.agents/skills/`. Running them through `flow-run` keeps the `/` skill menu focused on workbench tools and prevents a `draft` or `retired` flow from running by accident.

## Lifecycle

Each flow has a single **`status`** (`draft` → `trial` → `production` → `retired`) that sets how safely [`flow-run`](../skills/flow-run/SKILL.md) executes it: `draft` while authoring (warns and asks permission first), `trial` while practising (confirms every outside or state-changing action, and requires an extra explicit confirmation after showing drafts or dry-run outputs before any irreversible real-world change), `production` once trusted (supervised by default, or autonomous when explicitly permitted), and `retired` when archived. Full status, confirmation, and mode-override rules live in [`flow-run`](../skills/flow-run/SKILL.md#2-check-status-authority-limits-and-execution-mode).

Human confirmations happen in chat: quick confirmations use `AskQuestion`, while proposed actions that need time to review stop and report the proposed action so the user can continue, revise, or cancel in the next prompt.

## What a flow holds

- **Metadata** — `status`, `trigger` (`on-demand`, `schedule`, or `event`), and optional `state` (stateless by default).
- **Purpose and manifest sources** — what outcome the flow produces, linking to processed docs in [`.manifest/reference/`](../reference/) and [`.manifest/decisions/`](../decisions/).
- **Inputs and preconditions** — per-run parameters, task data placed in [`inputs/`](../../inputs/) (or a subdirectory inside `inputs/`), external sources, quick pre-flight checks, and the exact schedule or event when `trigger` is `schedule` or `event`.
- **Steps and gates** — ordered steps with inline `gate` stops before external or irreversible actions, inline failure rules on risky steps (skip item and log vs stop the run), and pitfalls learned during exploration.
- **Outputs** — where deliverables land (usually [`outputs/`](../../outputs/) or an external system) and how they are named.
- **Checks** — verifiable checks confirming the run succeeded.
- **Optional carry-over state** — only when a run spans multiple days, breaks large volume into chunks, or is paused by the user to continue later. Even when the state data live in an external system, the pointer to them sits in `runs/<flow>/` and is treated the same as internal state.

Design rationale and open questions are tracked in [`flow.initial.md`](../plans/flow.initial.md).

## Template

Name the file `<flow>.flow.md` using lowercase letters, numbers, and hyphens. Include optional `state` in frontmatter and `## Carry-over State` only when the flow carries state across runs.

```markdown
---
name: <flow>
description: "One-line summary in plain English for discovery and the flow-run picker."
status: draft
trigger: on-demand
---

# <Flow Title>

## Purpose & Manifest Sources

Short summary of the outcome this flow produces.

- Reference: [`../reference/<topic>.ref.md`](../reference/<topic>.ref.md)
- Decisions: [`../decisions/NNNN-short-title.decision.md`](../decisions/NNNN-short-title.decision.md) _(omit when none apply)_

## Inputs & Preconditions

- **Trigger detail:** _(include only when `trigger` is `schedule` or `event` — state the exact schedule or event)_
- **Parameters:** per-run values provided at invocation (for example, target period or recipient).
- **Task files & external sources:** expected path in `inputs/` (or `inputs/<flow>/`), and outside systems read.
- **Preconditions:** quick pre-flight checks before starting (access, required files present, no conflicting state).

## Steps & Gates

1. **<Step name>.** Exact action, tool or connector, filters, and paths.
   - **On failure:** stop the run and report _(or: skip the item, record it in the run log, and continue)_.
2. **<Step with outside or irreversible action>.** Prepare the draft or payload first.
   - **Gate (`quick confirm` | `stop and review`):** what to show the user in chat and confirm before acting.
   - **On failure:** stop the run and report _(or: skip the item, record it in the run log, and continue)_.
   - **Pitfall:** known edge case or guardrail to watch for.

## Outputs

- Exact file path and naming pattern in `outputs/`, and/or exact external record created or updated.

## Checks

- [ ] Verifiable check confirming expected outputs exist and match inputs.
- [ ] Verifiable check confirming counts, totals, or external updates succeeded without duplicate actions.

## Carry-over State

_Optional — include only when the flow carries state across runs, chunks large volume, or supports pause-and-resume._

- **Location:** `runs/<flow>/<state-file>` (holds the state directly, or a pointer to external state data, treated the same way).
- **Fields read and updated:** exact cursor, processed IDs, or pending items.
```

## Rules

- **One file per flow by default:** `<flow>.flow.md`. Add a companion folder `<flow>/` next to it only when the flow genuinely needs helper scripts, templates, or extra files (just like skill helper files).
- **Run flows through [`flow-run`](../skills/flow-run/SKILL.md).** Never link flows into `.agents/skills/` or run them raw without safety checks.
- **Do not change a flow during a run.** Log deviations in the run record under [`runs/<flow>/`](../../runs/) and update the flow afterwards with [`flow-capture`](../skills/flow-capture/SKILL.md).
- **Process `library/` files into `.manifest/` first.** Raw SOPs and reference files in [`library/`](../../library/) should be extracted and documented in [`.manifest/reference/`](../reference/) (or [`.manifest/decisions/`](../decisions/)) before a flow uses them. Flows should point to those processed manifest docs rather than reading raw `library/` files directly whenever possible.
- **Keep task data and secrets out of flows.** Per-run files belong in [`inputs/`](../../inputs/) (or a subdirectory of `inputs/`) and are never copied into `.manifest/`. Never store secret values or live personal/financial data in a flow.
- **Keep `decisions/` clean.** Put rules specific to one flow inside the flow itself; only add a decision record in [`.manifest/decisions/`](../decisions/) for durable, hard-to-reverse repo-level trade-offs.
- **List each flow** in [`routing.rule.md`](../rules/routing.rule.md).

## What does not belong here

- Records of each run, and optional carry-over state → [`runs/<flow>/`](../../runs/)
- Short-lived task data for a run → [`inputs/`](../../inputs/)
- Raw lasting source documents and SOPs → [`library/`](../../library/) (extract into `reference/` first)
- How a system, connector, or account works → [`reference/`](../reference/)
- Repo-wide durable policies and trade-offs → [`decisions/`](../decisions/)
- How the agent operates the workbench ([`flow-run`](../skills/flow-run/SKILL.md), [`flow-capture`](../skills/flow-capture/SKILL.md), [`flow-write`](../skills/flow-write/SKILL.md), etc.) → [`skills/`](../skills/)
- Disposable temporary work → `scratch/` (graduate reusable helpers into `.manifest/flows/<flow>/` when capturing a flow)
- A one-time outcome → a mission in [`plans/`](../plans/)
