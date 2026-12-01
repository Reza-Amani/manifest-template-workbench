# Flows

**Repeatable procedures the agent can run.** A flow is a step-by-step procedure written for an agent to follow. In a workbench, flows are the source code and the agent is what runs them.

Examples: "process this morning's supplier invoices", "send the weekly status report", "reconcile the bank statement each month".

## What a flow holds

- **Trigger** — what starts it: a schedule, an event, or on demand.
- **Steps** — what to do, in order.
- **Checks** — how to tell whether a run succeeded.
- **Gates** — named stops where a person must approve before an outside or irreversible action.
- **Autonomy level** — how much the flow is trusted: `0` shadow, `1` assisted, `2` gated, `3` autonomous.

The exact format is still being designed. See [`flow.initial.md`](../plans/flow.initial.md).

## Lifecycle

`draft` → `trial` → `trusted` → `retired`

A flow moves up the autonomy ladder after a set number of clean runs, and drops back after an incident.

## Rules

- **One file per flow:** `<flow>.flow.md`. Add a folder `<flow>/` next to it only when the flow needs extra files (templates, helper scripts, or separate checks).
- **Run flows through the `run-flow` skill.** Flows are not skills and are not linked into `.agents/skills/`, so a draft flow is never picked up by accident.
- **Do not change a flow during a run.** Log deviations in the run record and propose changes afterwards.
- **Link to sources.** If a flow was written from a document in [`library/`](../../library/), link to that document.
- **List each flow** in [`routing.rule.md`](../rules/routing.rule.md).

## What does not belong here

- Records of each run, and carry-over state → [`runs/<flow>/`](../../runs/)
- How a system or source works → [`reference/`](../reference/)
- How the agent operates the workbench (planning, capturing a flow, running a flow) → [`skills/`](../skills/)
- A one-time piece of work → a mission in [`plans/`](../plans/)
